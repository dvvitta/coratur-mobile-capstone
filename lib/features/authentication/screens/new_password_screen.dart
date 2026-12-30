import 'package:flutter/material.dart';

import '../../../core/constants/app_routes.dart';
import '../../../core/constants/breakpoints.dart';
import '../../../core/errors/app_failure.dart';
import '../repositories/auth_repository.dart';
import '../services/password_rules.dart';
import '../widgets/auth_colors.dart';
import '../widgets/auth_primary_button.dart';
import '../widgets/auth_scroll_view.dart';
import '../widgets/password_field.dart';

/// Langkah terakhir Lupa Password: membuat password baru setelah kode benar.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({
    super.key,
    required this.resetToken,
    this.authRepository,
  });

  final String resetToken;
  final AuthRepository? authRepository;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.authRepository?.resetPassword(
        resetToken: widget.resetToken,
        newPassword: _password.text,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Password berhasil diganti. Silakan masuk lagi.'),
        ),
      );
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    } on AppFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Breakpoints.compact),
            child: Form(
              key: _formKey,
              child: AuthScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 48),
                  const Text(
                    'Buat password baru',
                    key: Key('new_password_title'),
                    style: TextStyle(
                      color: AuthColors.title,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Minimal 8 karakter, dengan huruf besar, huruf kecil, '
                    'dan angka.',
                    style: TextStyle(color: AuthColors.muted, fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  PasswordField(
                    key: const Key('new_password_field'),
                    label: 'Password baru',
                    controller: _password,
                    validator: validateNewPassword,
                  ),
                  const SizedBox(height: 18),
                  PasswordField(
                    key: const Key('new_password_confirm_field'),
                    label: 'Ulangi password baru',
                    controller: _confirmation,
                    validator: (value) =>
                        validatePasswordConfirmation(value, _password.text),
                  ),
                  const SizedBox(height: 28),
                  AuthPrimaryButton(
                    key: const Key('new_password_submit'),
                    label: 'Simpan',
                    submitting: _submitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
