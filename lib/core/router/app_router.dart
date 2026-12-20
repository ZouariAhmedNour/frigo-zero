import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/placeholder_screen.dart';
import 'routes.dart';

/// Le router est exposé par Riverpod : à la PR 5, il écoutera l'état
/// d'authentification pour rediriger automatiquement (session conservée).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.fridge,
    routes: [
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