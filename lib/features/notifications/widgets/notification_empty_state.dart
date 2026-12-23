import 'package:flutter/material.dart';

/// Tampilan kosong ketika belum ada notifikasi atau semua log sudah dihapus.
class NotificationEmptyState extends StatelessWidget {
  const NotificationEmptyState({
    super.key,
    required this.onBackToHome,
    this.compact = false,
  });

  final VoidCallback onBackToHome;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final circleSize = compact ? 76.0 : 104.0;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: compact ? 16 : 32,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEBFF),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x187042F5),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.notifications_off_outlined,
                  size: compact ? 36 : 48,
                  color: const Color(0xFF7042F5),
                ),
              ),
              SizedBox(height: compact ? 12 : 20),
              Text(
                'Belum ada notifikasi',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 17 : 20,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1E1B4B),
                ),
              ),
              SizedBox(height: compact ? 6 : 8),
              Text(
                'Semua kabar seru tentang misi, bintang, dan karyamu akan muncul di sini!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 12 : 13.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF7C719C),
                  height: 1.4,
                ),
              ),
              SizedBox(height: compact ? 14 : 24),
              SizedBox(
                height: compact ? 42 : 48,
                child: FilledButton.icon(
                  key: const Key('notifications_empty_back_button'),
                  onPressed: onBackToHome,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF7042F5),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.home_rounded, size: 18),
                  label: Text(
                    'Kembali ke Beranda',
                    style: TextStyle(
                      fontSize: compact ? 13 : 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
