import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/failure.dart';
import 'package:frigo_zero/features/auth/data/firebase_auth_repository.dart';

void main() {
  test('email-already-in-use → message « déjà utilisé »', () {
    final failure = mapFirebaseAuthError(
      FirebaseAuthException(code: 'email-already-in-use'),
    );

    expect(failure, isA<AuthFailure>());
    expect(failure.message, contains('déjà utilisé'));
  });

  test('invalid-credential → message générique', () {
    final failure = mapFirebaseAuthError(
      FirebaseAuthException(code: 'invalid-credential'),
    );

    expect(failure.message, 'Email ou mot de passe incorrect.');
  });

  test('network-request-failed → NetworkFailure', () {
    final failure = mapFirebaseAuthError(
      FirebaseAuthException(code: 'network-request-failed'),
    );

    expect(failure, isA<NetworkFailure>());
  });

  test('exception inconnue → UnknownFailure', () {
    expect(mapFirebaseAuthError(Exception('?')), isA<UnknownFailure>());
  });
}