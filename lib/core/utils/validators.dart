/// Validateurs de formulaires. Chaque méthode renvoie `null` si la valeur est
/// valide, sinon le message d'erreur à afficher sous le champ.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _hasLetter = RegExp('[A-Za-z]');
  static final _hasDigit = RegExp(r'\d');

  static const passwordMinLength = 8;

  static String? notEmpty(String? value, {String field = 'Ce champ'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field est obligatoire.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return "L'email est obligatoire.";
    if (!_emailRegex.hasMatch(email)) {
      return "Format d'email invalide (ex. nom@exemple.com).";
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Le mot de passe est obligatoire.';
    if (password.length < passwordMinLength) {
      return 'Mot de passe trop court : $passwordMinLength caractères minimum.';
    }
    if (!password.contains(_hasLetter) || !password.contains(_hasDigit)) {
      return 'Le mot de passe doit contenir au moins une lettre et un chiffre.';
    }
    return null;
  }

  /// Renvoie un validateur qui compare la confirmation au mot de passe saisi.
  static String? Function(String?) confirmPassword(
    String Function() original,
  ) =>
      (value) {
        if (value == null || value.isEmpty) return 'Confirme ton mot de passe.';
        if (value != original()) return 'Les mots de passe ne correspondent pas.';
        return null;
      };

  static String? displayName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Le nom est obligatoire.';
    if (name.length < 2) return 'Le nom doit contenir au moins 2 caractères.';
    if (name.length > 40) return 'Le nom ne doit pas dépasser 40 caractères.';
    return null;
  }

    static String? itemName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return "Le nom de l'aliment est obligatoire.";
    if (name.length > 60) return '60 caractères maximum.';
    return null;
  }
}