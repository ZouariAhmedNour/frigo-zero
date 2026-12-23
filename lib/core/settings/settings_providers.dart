import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'key_value_store.dart';

/// Remplacé dans `main.dart` par le vrai stockage du téléphone.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => MemoryKeyValueStore(),
);

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Thème choisi : Auto (celui du téléphone), Clair ou Sombre.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.watch(keyValueStoreProvider).getString(SettingsKeys.themeMode);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode; // l'écran change tout de suite
    await ref
        .read(keyValueStoreProvider)
        .setString(SettingsKeys.themeMode, mode.name);
  }
}

final onboardingDoneProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

/// La présentation de l'app a-t-elle déjà été vue ?
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.watch(keyValueStoreProvider).getBool(SettingsKeys.onboardingDone) ??
      false;

  Future<void> complete() async {
    state = true;
    await ref.read(keyValueStoreProvider).setBool(SettingsKeys.onboardingDone, true);
  }
}