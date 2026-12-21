import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/loading_button.dart';
import '../viewmodels/forgot_password_view_model.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(forgotPasswordViewModelProvider.notifier)
        .sendResetLink(_emailController.text);
    if (!success || !mounted) return;

    context.showSuccessSnackBar(
      'Si un compte existe pour cet email, tu vas recevoir un lien.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(forgotPasswordViewModelProvider, context);
    final isLoading = ref.watch(forgotPasswordViewModelProvider).isLoading;

    return AuthScaffold(
      showBackButton: true,
      emoji: '🔑',
      title: 'Mot de passe oublié',
      subtitle: 'Entre ton email : on t’envoie un lien pour le réinitialiser.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              label: 'Envoyer le lien',
              icon: Icons.send_rounded,
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}