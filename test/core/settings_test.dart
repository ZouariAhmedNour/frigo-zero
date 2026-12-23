import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/router/auth_redirect.dart';
import 'package:frigo_zero/core/router/routes.dart';
import 'package:frigo_zero/core/settings/key_value_store.dart';
import 'package:frigo_zero/core/settings/settings_providers.dart';
import 'package:frigo_zero/features/auth/domain/app_user.dart';
import 'package:material_ui/material_ui.dart';

ProviderContainer _container(KeyValueStore store) {
  final container = ProviderContainer(
    overrides: [keyValueStoreProvider.overrideWithValue(store)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('le thème choisi est retrouvé à la réouverture', () async {
    final store = MemoryKeyValueStore();
    final first = _container(store);
    expect(first.read(themeModeProvider), ThemeMode.system);

    await first.read(themeModeProvider.notifier).select(ThemeMode.dark);

    expect(_container(store).read(themeModeProvider), ThemeMode.dark);
  });

  test('la présentation n’est vue qu’une fois', () async {
    final store = MemoryKeyValueStore();
    final first = _container(store);
    expect(first.read(onboardingDoneProvider), isFalse);

    await first.read(onboardingDoneProvider.notifier).complete();

    expect(_container(store).read(onboardingDoneProvider), isTrue);
  });

  group('redirection de la présentation', () {
    const noUser = AsyncData<AppUser?>(null);
    const verified = AsyncData<AppUser?>(
      AppUser(uid: '1', email: 'a@b.com', emailVerified: true),
    );

    test('premier lancement : présentation avant tout', () {
      expect(authRedirect(noUser, Routes.login, onboardingDone: false),
          Routes.onboarding);
      expect(authRedirect(noUser, Routes.onboarding, onboardingDone: false),
          isNull);
    });

    test('présentation terminée : on la quitte', () {
      expect(authRedirect(noUser, Routes.onboarding), Routes.login);
      expect(authRedirect(verified, Routes.onboarding), Routes.fridge);
    });
  });
}