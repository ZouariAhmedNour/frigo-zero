import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/app_user.dart';
import 'routes.dart';

/// Pages accessibles sans être connecté.
const _publicRoutes = {Routes.login, Routes.register, Routes.forgotPassword};

/// Décide vers où rediriger selon la présentation et l'état de connexion.
/// Renvoie `null` pour rester sur la page demandée.
String? authRedirect(
  AsyncValue<AppUser?> auth,
  String location, {
  bool onboardingDone = true,
}) {
  // 0. Premier lancement : présentation de l'app avant tout le reste.
  if (!onboardingDone) {
    return location == Routes.onboarding ? null : Routes.onboarding;
  }

  // 1. Firebase restaure encore la session : on attend sur le splash.
  if (auth is AsyncLoading) {
    return location == Routes.splash ? null : Routes.splash;
  }

  final user = switch (auth) {
    AsyncData(:final value) => value,
    _ => null,
  };
  final isPublic = _publicRoutes.contains(location);

  // 2. Personne de connecté : seules les pages publiques sont autorisées.
  if (user == null) return isPublic ? null : Routes.login;

  // 3. Connecté mais email non vérifié : bloqué sur l'écran de vérification.
  if (!user.emailVerified) {
    return location == Routes.verifyEmail ? null : Routes.verifyEmail;
  }

  // 4. Connecté et vérifié : on quitte les pages d'accueil et de connexion.
  if (isPublic ||
      location == Routes.splash ||
      location == Routes.verifyEmail ||
      location == Routes.onboarding) {
    return Routes.fridge;
  }
  return null;
}