/// Aturan password baru; sama dengan validasi di backend.
String? validateNewPassword(String value) {
  if (value.isEmpty) return 'Password baru wajib diisi';
  if (value.length < 8) return 'Password minimal 8 karakter';
  if (!value.contains(RegExp('[a-z]')) ||
      !value.contains(RegExp('[A-Z]')) ||
      !value.contains(RegExp('[0-9]'))) {
    return 'Pakai huruf besar, huruf kecil, dan angka';
  }
  return null;
}

String? validatePasswordConfirmation(String value, String password) {
  if (value.isEmpty) return 'Ulangi password barunya';
  return value == password ? null : 'Password tidak cocok';
}
