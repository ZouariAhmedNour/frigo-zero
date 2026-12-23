import 'package:shared_preferences/shared_preferences.dart';

/// Clés des préférences enregistrées sur le téléphone.
abstract final class SettingsKeys {
  static const themeMode = 'theme_mode';
  static const onboardingDone = 'onboarding_done';

  static const all = {themeMode, onboardingDone};
}

/// Petit stockage clé → valeur (abstraction de shared_preferences).
abstract interface class KeyValueStore {
  bool? getBool(String key);
  String? getString(String key);
  Future<void> setBool(String key, bool value);
  Future<void> setString(String key, String value);
}

/// Implémentation réelle, sur le téléphone.
class PrefsKeyValueStore implements KeyValueStore {
  PrefsKeyValueStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<PrefsKeyValueStore> create() async => PrefsKeyValueStore(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: SettingsKeys.all,
          ),
        ),
      );

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
}

/// Implémentation en mémoire (tests, ou valeur par défaut).
class MemoryKeyValueStore implements KeyValueStore {
  MemoryKeyValueStore([Map<String, Object>? initial]) : _values = {...?initial};

  final Map<String, Object> _values;

  @override
  bool? getBool(String key) => switch (_values[key]) {
        final bool value => value,
        _ => null,
      };

  @override
  String? getString(String key) => switch (_values[key]) {
        final String value => value,
        _ => null,
      };

  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;

  @override
  Future<void> setString(String key, String value) async => _values[key] = value;
}