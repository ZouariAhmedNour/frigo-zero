/// Tous les chemins de l'application, au même endroit.
abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';

  static const fridge = '/';
  static const inventory = '/inventory';
  static const profile = '/profile';
  static const scan = '/scan';

  /// Formulaire d'aliment : `/item/new` (ajout) ou `/item/{id}` (modification).
  static const itemForm = '/item/:id';
  static const newItemId = 'new';

  static String item(String id) => '/item/$id';
  static String get newItem => item(newItemId);

    /// Fiche détail d'un aliment (avec son modèle 3D).
  static const foodDetails = '/food/:id';
  static String food(String id) => '/food/$id';

  static const recipes = '/recipes';
}