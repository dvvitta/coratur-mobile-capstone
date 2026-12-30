import 'package:flutter/material.dart';

import 'auth_colors.dart';
import 'auth_text_field.dart';

/// Kolom password dengan tombol lihat/sembunyikan.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    this.hintText,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String value) validator;
  final String? hintText;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) => AuthTextField(
    label: widget.label,
    controller: widget.controller,
    hintText: widget.hintText,
    obscureText: _obscure,
    validator: (value) => widget.validator(value ?? ''),
    suffix: IconButton(
      tooltip: _obscure ? 'Lihat password' : 'Sembunyikan password',
      onPressed: () => setState(() => _obscure = !_obscure),
      icon: Icon(
        _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AuthColors.muted,
      ),
    ),
  );
}
