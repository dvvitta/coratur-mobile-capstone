import 'package:flutter/material.dart';

import '../../../core/constants/breakpoints.dart';
import '../../../core/errors/app_failure.dart';
import '../../authentication/services/password_rules.dart';
import '../../authentication/widgets/auth_primary_button.dart';
import '../../authentication/widgets/auth_text_field.dart';
import '../../authentication/widgets/password_field.dart';

/// Popup ganti nama. Mengembalikan true bila tersimpan.
Future<bool> showEditNameSheet(
  BuildContext context, {
  required String currentName,
  required Future<void> Function(String name) onSubmit,
}) => _show(context, _EditNameForm(currentName: currentName, onSubmit: onSubmit));

/// Popup ganti password. Mengembalikan true bila tersimpan.
Future<bool> showChangePasswordSheet(
  BuildContext context, {
  required Future<void> Function(String current, String next) onSubmit,
}) => _show(context, _ChangePasswordForm(onSubmit: onSubmit));

/// Sheet dari bawah di HP, modal di tengah untuk layar lebar.
Future<bool> _show(BuildContext context, Widget form) async {
  final barrier = Colors.black.withValues(alpha: 0.35);
  final saved = MediaQuery.sizeOf(context).width >= Breakpoints.compact
      ? await showDialog<bool>(
          context: context,
          useRootNavigator: false,
          barrierColor: barrier,
          builder: (_) => Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: form,
            ),
          ),
        )
      : await showModalBottomSheet<bool>(
          context: context,
          useRootNavigator: false,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: Colors.white,
          barrierColor: barrier,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: form,
          ),
        );
  return saved ?? false;
}

class _EditNameForm extends StatefulWidget {
  const _EditNameForm({required this.currentName, required this.onSubmit});

  final String currentName;
  final Future<void> Function(String name) onSubmit;

  @override
  State<_EditNameForm> createState() => _EditNameFormState();
}

class _EditNameFormState extends State<_EditNameForm> {
  late final _name = TextEditingController(text: widget.currentName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _FormBody(
    title: 'Ganti Nama',
    onSubmit: () => widget.onSubmit(_name.text.trim()),
    fields: [
      AuthTextField(
        key: const Key('edit_name_field'),
        label: 'Nama',
        controller: _name,
        validator: (value) {
          final name = (value ?? '').trim();
          if (name.isEmpty) return 'Nama wajib diisi';
          return name.length > 80 ? 'Nama maksimal 80 karakter' : null;
        },
      ),
    ],
  );
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm({required this.onSubmit});

  final Future<void> Function(String current, String next) onSubmit;

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _FormBody(
    title: 'Ganti Password',
    onSubmit: () => widget.onSubmit(_current.text, _next.text),
    fields: [
      PasswordField(
        key: const Key('current_password_field'),
        label: 'Password lama',
        controller: _current,
        validator: (value) =>
            value.isEmpty ? 'Password lama wajib diisi' : null,
      ),
      PasswordField(
        key: const Key('next_password_field'),
        label: 'Password baru',
        controller: _next,
        hintText: 'Huruf besar, kecil, dan angka',
        validator: validateNewPassword,
      ),
      PasswordField(
        key: const Key('confirm_password_field'),
        label: 'Ulangi password baru',
        controller: _confirmation,
        validator: (value) => validatePasswordConfirmation(value, _next.text),
      ),
    ],
  );
}

/// Kerangka form: judul, kolom, pesan error, dan tombol simpan berloader.
class _FormBody extends StatefulWidget {
  const _FormBody({
    required this.title,
    required this.fields,
    required this.onSubmit,
  });

  final String title;
  final List<Widget> fields;
  final Future<void> Function() onSubmit;

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  String? _error;

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error is AppFailure
            ? error.message
            : 'Belum tersimpan. Periksa jaringan, lalu coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E1B4B),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            for (final field in widget.fields) ...[
              const SizedBox(height: 14),
              field,
            ],
            if (_error case final error?) ...[
              const SizedBox(height: 14),
              Text(
                error,
                key: const Key('account_form_error'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFD32F2F),
                ),
              ),
            ],
            const SizedBox(height: 22),
            AuthPrimaryButton(
              key: const Key('account_form_submit'),
              label: 'Simpan',
              submitting: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
