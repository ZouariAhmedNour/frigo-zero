import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/settings/key_value_store.dart';
import 'core/settings/settings_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase et les préférences se chargent en parallèle.
  final (_, store) = await (
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    PrefsKeyValueStore.create(),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
      child: const FrigoZeroApp(),
    ),
  );
}