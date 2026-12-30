import 'package:flutter/material.dart';

/// Tombol untuk membersihkan History.
///
/// Tombol hapus baru muncul setelah "Bersihkan" ditekan, supaya anak tidak
/// menghapus karyanya tanpa sengaja saat menggulir.
class HistoryManageBar extends StatelessWidget {
  const HistoryManageBar({
    super.key,
    required this.managing,
    required this.onToggle,
    required this.onDeleteAll,
  });

  final bool managing;
  final VoidCallback onToggle;

  /// Null saat penghapusan sedang berjalan.
  final VoidCallback? onDeleteAll;

  static const _red = Color(0xFFE11D48);
  static const _purple = Color(0xFF6C42F5);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (managing) ...[
          _button(
            key: const Key('history_delete_all'),
            icon: Icons.delete_sweep_rounded,
            label: 'Hapus Semua',
            color: _red,
            onPressed: onDeleteAll,
          ),
          const Spacer(),
        ],
        _button(
          key: const Key('history_manage'),
          icon: managing ? Icons.check_rounded : Icons.delete_outline_rounded,
          label: managing ? 'Selesai' : 'Bersihkan',
          color: _purple,
          onPressed: onToggle,
        ),
      ],
    );
  }

  Widget _button({
    required Key key,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) => TextButton.icon(
    key: key,
    onPressed: onPressed,
    icon: Icon(icon, size: 19),
    label: Text(label),
    style: TextButton.styleFrom(
      foregroundColor: color,
      backgroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
