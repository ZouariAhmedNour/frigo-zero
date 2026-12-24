import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_ai/firebase_ai.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../food/domain/food_category.dart';
import '../domain/receipt_parser.dart';
import '../domain/scanned_item.dart';

/// Schéma imposé à Gemini : la réponse est TOUJOURS un JSON de cette forme.
final receiptSchema = Schema.object(
  properties: {
    'purchaseDate': Schema.string(
      description: 'Date du ticket au format AAAA-MM-JJ.',
    ),
    'items': Schema.array(
      items: Schema.object(
        properties: {
          'name': Schema.string(
            description: 'Nom court et lisible en français, ex. "Lait demi-écrémé".',
          ),
          'category': Schema.enumString(
            enumValues: [for (final c in FoodCategory.values) c.name],
          ),
          'quantity': Schema.integer(),
          'isFood': Schema.boolean(),
          'shelfLifeDays': Schema.integer(
            description: 'Durée de conservation typique après achat, en jours.',
          ),
        },
      ),
    ),
  },
  optionalProperties: ['purchaseDate'],
);

String buildReceiptPrompt(String receiptText) => '''
Tu aides une application anti-gaspillage. Voici le texte brut (OCR) d'un
ticket de caisse. Extrais chaque article acheté.

Règles :
- name : nom court et lisible en français (« LAIT DEMI ECREME 1L » → « Lait demi-écrémé »).
- category : la catégorie la plus adaptée parmi les valeurs autorisées.
- quantity : nombre d'unités (une ligne « 2 x 1.450 » sous l'article signifie 2).
- isFood : false pour les produits non alimentaires (lessive, hygiène, papier…).
- shelfLifeDays : durée de conservation typique à partir de l'achat, rangé
  correctement (ex. yaourt 14, poulet frais 2, tomates 7, œufs 21, beurre 30).
- Ignore les lignes qui ne sont pas des articles : total, espèces, rendu, TVA,
  en-tête du magasin, numéro de ticket.
- purchaseDate : la date du ticket, si elle est présente.

Texte du ticket :
"""
$receiptText
"""
''';

/// Analyse intelligente du ticket avec Gemini (Firebase AI Logic).
class GeminiReceiptParser implements ReceiptParser {
  GeminiReceiptParser(this._model);

  final GenerativeModel _model;

  @override
  Future<Result<ReceiptScanResult>> parse(String receiptText) => Result.guard(
        () async {
          final response = await _model
              .generateContent([Content.text(buildReceiptPrompt(receiptText))])
              .timeout(const Duration(seconds: 30));
          final json = response.text;
          if (json == null || json.isEmpty) {
            throw const FormatException('Réponse vide de Gemini.');
          }
          return receiptFromGeminiJson(jsonDecode(json) as Map<String, dynamic>);
        },
        onError: (error) {
          debugPrint('❌ Gemini : $error');
          return const UnknownFailure("L'analyse intelligente du ticket a échoué.");
        },
      );
}

/// Convertit (et sécurise) la réponse JSON de Gemini.
ReceiptScanResult receiptFromGeminiJson(
  Map<String, dynamic> json, {
  DateTime? now,
}) {
  final rawItems = json['items'];
  final items = <ScannedItem>[
    if (rawItems is List)
      for (final raw in rawItems.whereType<Map<String, dynamic>>())
        if ((raw['name'] as String? ?? '').trim().isNotEmpty)
          _itemFromJson(raw),
  ];

  final date = DateTime.tryParse(json['purchaseDate'] as String? ?? '');
  final today = now ?? DateTime.now();
  return ReceiptScanResult(
    items: items,
    // Une date dans le futur est forcément une erreur de lecture.
    purchaseDate: date != null && !date.isAfter(today) ? date : null,
  );
}

ScannedItem _itemFromJson(Map<String, dynamic> raw) {
  final name = (raw['name'] as String).trim();
  final category = FoodCategory.fromName(raw['category'] as String?);
  final quantity = (raw['quantity'] as num?)?.toInt() ?? 1;
  final shelfLife =
      (raw['shelfLifeDays'] as num?)?.toInt() ?? category.defaultShelfLifeDays;

  return ScannedItem(
    name: name.length > 60 ? name.substring(0, 60) : name,
    category: category,
    quantity: quantity.clamp(1, 99).toInt(),
    isFood: raw['isFood'] as bool? ?? true,
    shelfLifeDays: shelfLife.clamp(1, 365).toInt(),
  );
}