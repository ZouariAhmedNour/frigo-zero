import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frigo_zero/core/error/failure.dart';
import 'package:frigo_zero/core/error/result.dart';
import 'package:frigo_zero/features/auth/data/auth_providers.dart';
import 'package:frigo_zero/features/auth/domain/app_user.dart';
import 'package:frigo_zero/features/auth/domain/auth_repository.dart';
import 'package:frigo_zero/features/auth/presentation/viewmodels/login_view_model.dart';

/// Faux repository : renvoie le résultat qu'on lui donne, sans Firebase.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.signInResult);

  final Result<void> signInResult;

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) async =>
      signInResult;

  @override
  Stream<AppUser?> authStateChanges() => const Stream.empty();

  @override
  AppUser? get currentUser => null;

  @override
  Future<Result<void>> signUp({
    required String displayName,
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> sendEmailVerification() => throw UnimplementedError();

  @override
  Future<Result<bool>> reloadAndCheckEmailVerified() =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}

   @override
  Future<Result<void>> signInWithGoogle() => throw UnimplementedError();
}

ProviderContainer _container(AuthRepository repository) {
  final container = ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('connexion réussie : renvoie true et revient au repos', () async {
    final container = _container(FakeAuthRepository(const Result.ok(null)));
    final subscription = container.listen(loginViewModelProvider, (_, _) {});

    final success = await container
        .read(loginViewModelProvider.notifier)
        .signIn(email: 'ahmed@exemple.com', password: 'frigo2026');

    expect(success, isTrue);
    expect(subscription.read(), isA<AsyncData<void>>());
  });

  test("connexion refusée : renvoie false et expose l'erreur", () async {
    const failure = AuthFailure('Email ou mot de passe incorrect.');
    final container = _container(FakeAuthRepository(const Result.err(failure)));
    final subscription = container.listen(loginViewModelProvider, (_, _) {});

    final success = await container
        .read(loginViewModelProvider.notifier)
        .signIn(email: 'ahmed@exemple.com', password: 'mauvais');

    expect(success, isFalse);
    expect(subscription.read().error, failure);
  });
}