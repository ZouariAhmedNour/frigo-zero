import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Implémentation de [AuthRepository] avec Firebase Authentication
/// et Google Sign-In.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._googleSignIn) {
    // Emails de vérification et de réinitialisation en français.
    unawaited(_auth.setLanguageCode('fr'));
  }

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  /// Google Sign-In doit être initialisé une seule fois avant utilisation.
  Future<void>? _googleInit;

  Future<void> _ensureGoogleInitialized() async {
    try {
      await (_googleInit ??= _googleSignIn.initialize(
        serverClientId: AppConfig.googleServerClientId,
      ));
    } catch (_) {
      _googleInit = null; // on réessaiera au prochain appel
      rethrow;
    }
  }

  @override
  Stream<AppUser?> authStateChanges() => _auth.userChanges().map(_toAppUser);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Future<Result<void>> signUp({
    required String displayName,
    required String email,
    required String password,
  }) =>
      Result.guard(
        () async {
          final credential = await _auth.createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
          final user = credential.user!;
          await user.updateDisplayName(displayName.trim());
          await user.sendEmailVerification();
        },
        onError: mapFirebaseAuthError,
      );

  @override
  Future<Result<void>> signIn({
    required String email,
    required String password,
  }) =>
      Result.guard(
        () => _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
        onError: mapFirebaseAuthError,
      );

  @override
  Future<Result<void>> signInWithGoogle() => Result.guard(
        () async {
          await _ensureGoogleInitialized();
          final account = await _googleSignIn.authenticate();
          final idToken = account.authentication.idToken;
          final credential = GoogleAuthProvider.credential(idToken: idToken);
          await _auth.signInWithCredential(credential);
        },
        onError: mapFirebaseAuthError,
      );

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) => Result.guard(
        () => _auth.sendPasswordResetEmail(email: email.trim()),
        onError: mapFirebaseAuthError,
      );

  @override
  Future<Result<void>> sendEmailVerification() => Result.guard(
        () async {
          final user = _auth.currentUser;
          if (user == null) {
            throw FirebaseAuthException(code: 'no-current-user');
          }
          await user.sendEmailVerification();
        },
        onError: mapFirebaseAuthError,
      );

  @override
  Future<Result<bool>> reloadAndCheckEmailVerified() => Result.guard(
        () async {
          await _auth.currentUser?.reload();
          final verified = _auth.currentUser?.emailVerified ?? false;
          // Force un nouveau jeton : le flux userChanges() réémet l'utilisateur
          // à jour, et le router le redirige automatiquement vers le frigo.
          if (verified) await _auth.currentUser?.getIdToken(true);
          return verified;
        },
        onError: mapFirebaseAuthError,
      );

  @override
  Future<void> signOut() async {
    if (_googleInit != null) await _googleSignIn.signOut();
    await _auth.signOut();
  }

  static AppUser? _toAppUser(User? user) => user == null
      ? null
      : AppUser(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoURL,
          emailVerified: user.emailVerified,
        );
}

/// Traduit une exception Firebase Auth ou Google Sign-In en message clair.
Failure mapFirebaseAuthError(Object error) {
  if (error is GoogleSignInException) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled => const CancelledFailure(),
      _ => const AuthFailure(
          'Connexion Google impossible. Vérifie ta connexion et réessaie.',
        ),
    };
  }

  if (error is! FirebaseAuthException) return const UnknownFailure();

  return switch (error.code) {
    'email-already-in-use' =>
      const AuthFailure('Cet email est déjà utilisé par un autre compte.'),
    'invalid-email' => const AuthFailure("L'adresse email n'est pas valide."),
    'weak-password' =>
      const AuthFailure('Mot de passe trop faible : choisis-en un plus long.'),
    'user-not-found' || 'wrong-password' || 'invalid-credential' =>
      const AuthFailure('Email ou mot de passe incorrect.'),
    'user-disabled' => const AuthFailure('Ce compte a été désactivé.'),
    'too-many-requests' =>
      const AuthFailure('Trop de tentatives. Réessaie dans quelques minutes.'),
    'network-request-failed' => const NetworkFailure(),
    'operation-not-allowed' =>
      const AuthFailure("Cette méthode de connexion n'est pas activée."),
    'account-exists-with-different-credential' => const AuthFailure(
        'Un compte existe déjà avec cet email via une autre méthode.',
      ),
    'no-current-user' =>
      const AuthFailure('Session expirée : reconnecte-toi.'),
    _ => AuthFailure(error.message ?? "Erreur d'authentification."),
  };
}