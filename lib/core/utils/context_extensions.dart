import 'package:material_ui/material_ui.dart';

/// Raccourcis pour afficher des messages depuis n'importe quel écran :
/// `context.showErrorSnackBar('Email déjà utilisé')`.
extension SnackBarX on BuildContext {
  void showErrorSnackBar(String message) => _show(message, isError: true);

  void showSuccessSnackBar(String message) => _show(message, isError: false);

  void _show(String message, {required bool isError}) {
    final scheme = Theme.of(this).colorScheme;

    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              isError ? scheme.errorContainer : scheme.primaryContainer,
          content: Text(
            message,
            style: TextStyle(
              color:
                  isError ? scheme.onErrorContainer : scheme.onPrimaryContainer,
            ),
          ),
        ),
      );
  }
}