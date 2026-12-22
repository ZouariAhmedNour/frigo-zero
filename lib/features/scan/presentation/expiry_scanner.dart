import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/result.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../core/utils/date_format.dart';
import '../data/expiry_date_parser.dart';
import '../data/scan_providers.dart';

/// Photo de l'emballage → OCR → dates proposées → choix de l'utilisateur.
/// Renvoie la date confirmée, ou `null` si l'utilisateur annule.
Future<DateTime?> scanExpiryDate(BuildContext context, WidgetRef ref) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Photographier la date'),
            subtitle: const Text('Cadre bien la date, sans reflet'),
            onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choisir une photo'),
            onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  final picked = await ImagePicker().pickImage(
    source: source,
    maxWidth: 2048,
    imageQuality: 90,
  );
  if (picked == null || !context.mounted) return null;

  // Indicateur bloquant pendant la lecture (quelques dixièmes de seconde).
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const PopScope(
      canPop: false,
      child: Center(child: CircularProgressIndicator()),
    ),
  );
  final ocr = await ref.read(textRecognizerServiceProvider).recognize(picked.path);
  navigator.pop();
  if (!context.mounted) return null;

  final String text;
  switch (ocr) {
    case Ok(:final value):
      text = value;
    case Err(:final failure):
      context.showErrorSnackBar(failure.message);
      return null;
  }

  final candidates = const ExpiryDateParser().parse(text);
  if (candidates.isEmpty) {
    context.showErrorSnackBar(
      'Aucune date trouvée. Rapproche-toi de la date et évite les reflets.',
    );
    return null;
  }

  return showModalBottomSheet<DateTime>(
    context: context,
    showDragHandle: true,
    builder: (_) => _ExpiryChoiceSheet(candidates: candidates.take(3).toList()),
  );
}

class _ExpiryChoiceSheet extends StatelessWidget {
  const _ExpiryChoiceSheet({required this.candidates});

  final List<ExpiryCandidate> candidates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final best = candidates.first.date;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('📅', textAlign: TextAlign.center, style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              'Date trouvée sur l’emballage',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              formatDate(best),
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, best),
              icon: const Icon(Icons.check_rounded),
              label: const Text('Utiliser cette date'),
            ),
            for (final other in candidates.skip(1)) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, other.date),
                child: Text('Plutôt le ${formatDate(other.date)}'),
              ),
            ],
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aucune n’est bonne'),
            ),
          ],
        ),
      ),
    );
  }
}