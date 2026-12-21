import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/views/forgot_password_screen.dart';
import '../../features/auth/presentation/views/login_screen.dart';
import '../../features/auth/presentation/views/register_screen.dart';
import '../../features/auth/presentation/views/verify_email_screen.dart';
import '../widgets/placeholder_screen.dart';
import 'routes.dart';

/// Le router est exposé par Riverpod : à la PR 5, il écoutera l'état
/// d'authentification pour rediriger automatiquement (session conservée).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // Temporaire : à la PR 5, la redirection choisira l'écran selon la session.
    initialLocation: Routes.login,
    routes: [
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: Routes.fridge,
        builder: (context, state) =>
            const PlaceholderScreen(title: 'Mon frigo'),
      ),
    ],
    errorBuilder: (context, state) =>
        const PlaceholderScreen(title: 'Page introuvable'),
  );
});