import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/form_view_model.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../core/widgets/loading_button.dart';
import '../viewmodels/verify_email_view_model.dart';
import '../widgets/auth_scaffold.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  static const _cooldownSeconds = 60;

  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    // Un email vient d'être envoyé : on bloque le renvoi pendant 60 s.
    _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _secondsLeft = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft--);
    });
  }

  Future<void> _checkVerified() async {
    final verified =
        await ref.read(verifyEmailViewModelProvider.notifier).checkVerified();
    if (!verified || !mounted) return;

    context.showSuccessSnackBar('Email vérifié, bienvenue ! 🎉');
    context.go(Routes.fridge);
  }

  Future<void> _resend() async {
    final sent =
        await ref.read(verifyEmailViewModelProvider.notifier).resendEmail();
    if (!sent || !mounted) return;

    context.showSuccessSnackBar('Email renvoyé.');
    setState(_startCooldown);
  }

  Future<void> _signOut() async {
    await ref.read(verifyEmailViewModelProvider.notifier).signOut();
    if (mounted) context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listenForErrors(verifyEmailViewModelProvider, context);
    final isLoading = ref.watch(verifyEmailViewModelProvider).isLoading;
    final email = ref.read(verifyEmailViewModelProvider.notifier).email;
    final canResend = _secondsLeft == 0 && !isLoading;

    return AuthScaffold(
      emoji: '📬',
      title: 'Vérifie ton email',
      subtitle: 'On a envoyé un lien de confirmation à\n$email\n'
          'Clique dessus, puis reviens ici.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadingButton(
            label: "J'ai vérifié mon email",
            icon: Icons.verified_rounded,
            isLoading: isLoading,
            onPressed: _checkVerified,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: canResend ? _resend : null,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              _secondsLeft > 0
                  ? "Renvoyer l'email ($_secondsLeft s)"
                  : "Renvoyer l'email",
            ),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: isLoading ? null : _signOut,
            child: const Text('Utiliser un autre compte'),
          ),
        ],
      ),
    );
  }
}