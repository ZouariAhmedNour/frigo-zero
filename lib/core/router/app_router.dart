import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_providers.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/views/forgot_password_screen.dart';
import '../../features/auth/presentation/views/login_screen.dart';
import '../../features/auth/presentation/views/register_screen.dart';
import '../../features/auth/presentation/views/splash_screen.dart';
import '../../features/auth/presentation/views/verify_email_screen.dart';
import '../../features/food/presentation/views/food_detail_screen.dart';
import '../../features/food/presentation/views/food_form_screen.dart';
import '../../features/food/presentation/views/inventory_screen.dart';
import '../../features/fridge/presentation/views/fridge_screen.dart';
import '../../features/onboarding/presentation/views/onboarding_screen.dart';
import '../../features/profile/presentation/views/profile_screen.dart';
import '../../features/recipes/presentation/views/recipes_screen.dart';
import '../../features/scan/presentation/views/scan_screen.dart';
import '../settings/settings_providers.dart';
import '../widgets/app_shell.dart';
import '../widgets/placeholder_screen.dart';
import 'auth_redirect.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Ponts entre Riverpod et go_router : le router se réévalue
  // quand la connexion change ou quand la présentation est terminée.
  final authState = ValueNotifier<AsyncValue<AppUser?>>(const AsyncLoading());
  ref.listen(
    authStateProvider,
    (_, next) => authState.value = next,
    fireImmediately: true,
  );
  final onboardingDone = ValueNotifier<bool>(ref.read(onboardingDoneProvider));
  ref.listen(onboardingDoneProvider, (_, next) => onboardingDone.value = next);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: Listenable.merge([authState, onboardingDone]),
    redirect: (context, state) => authRedirect(
      authState.value,
      state.matchedLocation,
      onboardingDone: onboardingDone.value,
    ),
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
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

      // Écrans principaux avec la barre de navigation du bas.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.fridge,
                builder: (context, state) => const FridgeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.inventory,
                builder: (context, state) => const InventoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Écrans en plein écran, par-dessus la barre de navigation.
      GoRoute(
        path: Routes.itemForm,
        builder: (context, state) =>
            FoodFormScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.scan,
        builder: (context, state) => const ScanScreen(),
      ),
      GoRoute(
        path: Routes.foodDetails,
        builder: (context, state) =>
            FoodDetailScreen(itemId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.recipes,
        builder: (context, state) => const RecipesScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        const PlaceholderScreen(title: 'Page introuvable'),
  );

  ref.onDispose(() {
    router.dispose();
    authState.dispose();
    onboardingDone.dispose();
  });
  return router;
});