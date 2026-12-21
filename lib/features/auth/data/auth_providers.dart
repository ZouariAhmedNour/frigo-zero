import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'firebase_auth_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn.instance,
);

/// Le reste de l'app dépend de [AuthRepository], pas de Firebase.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(googleSignInProvider),
  ),
);

/// Utilisateur connecté en temps réel (`null` si déconnecté).
/// Firebase restaure automatiquement la session au démarrage de l'app.
final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Identifiant de l'utilisateur connecté (`null` si personne).
final currentUserIdProvider = Provider<String?>(
  (ref) => switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value?.uid,
    _ => null,
  },
);