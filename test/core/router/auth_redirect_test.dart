import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/router/auth_redirect.dart';
import 'package:frigo_zero/core/router/routes.dart';
import 'package:frigo_zero/features/auth/domain/app_user.dart';

const _verified = AppUser(uid: '1', email: 'a@b.com', emailVerified: true);
const _unverified = AppUser(uid: '1', email: 'a@b.com');
const _signedOut = AsyncData<AppUser?>(null);

void main() {
  test('session en chargement → splash', () {
    expect(
      authRedirect(const AsyncLoading<AppUser?>(), Routes.fridge),
      Routes.splash,
    );
  });

  test('déconnecté sur une page privée → connexion', () {
    expect(authRedirect(_signedOut, Routes.fridge), Routes.login);
  });

  test('déconnecté sur une page publique → reste', () {
    expect(authRedirect(_signedOut, Routes.register), isNull);
  });

  test('email non vérifié → écran de vérification', () {
    expect(
      authRedirect(const AsyncData(_unverified), Routes.fridge),
      Routes.verifyEmail,
    );
  });

  test('connecté et vérifié sur la connexion → frigo', () {
    expect(
      authRedirect(const AsyncData(_verified), Routes.login),
      Routes.fridge,
    );
  });

  test('connecté et vérifié sur le frigo → reste', () {
    expect(authRedirect(const AsyncData(_verified), Routes.fridge), isNull);
  });
}