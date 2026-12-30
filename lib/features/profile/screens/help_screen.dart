import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../home/widgets/home_background.dart';

/// Halaman Pusat Bantuan SKETCHOO, dibuka dari Profil -> Pengaturan -> Bantuan.
class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  static const _supportEmail = 'bantuan@sketchoo.id';

  static const _faqItems = <_HelpFaqItem>[
    _HelpFaqItem(
      icon: Icons.brush_rounded,
      color: Color(0xFF6C42F5),
      question: 'Bagaimana cara bermain Sketch Challenge?',
      answer:
          'Pilih level di menu Sketch Challenge, ikuti garis petunjuk untuk menggambar, lalu tekan selesai untuk mendapatkan 1 sampai 3 bintang dan EXP.',
    ),
    _HelpFaqItem(
      icon: Icons.bolt_rounded,
      color: Color(0xFF7C4DFF),
      question: 'Bagaimana cara mendapat bintang, EXP, dan naik level?',
      answer:
          'Bintang adalah nilai gambarmu di Sketch Challenge: 1 bintang dapat 10 EXP, 2 bintang 15 EXP, dan 3 bintang 20 EXP. Tiap level dihitung sekali; mengulang hanya menambah EXP kalau bintangmu naik. Jawaban benar di Jelajah Cilik dapat 5 EXP, dan misi selesai menambah EXP sesuai hadiahnya. Setiap 100 EXP kamu naik satu level!',
    ),
    _HelpFaqItem(
      icon: Icons.auto_stories_rounded,
      color: Color(0xFFEC4899),
      question: 'Bagaimana cara memakai Sketch to Story?',
      answer:
          'Buka Sketch to Story, pilih "Gambar di Canvas" atau "Upload Gambar", lalu tekan "Mulai Sekarang" untuk mengubah gambarmu menjadi cerita seru lengkap dengan suara.',
    ),
    _HelpFaqItem(
      icon: Icons.explore_rounded,
      color: Color(0xFF10B981),
      question: 'Apa saja permainan di Jelajah Cilik?',
      answer:
          'Di Jelajah Cilik kamu bisa bermain Kenali Huruf dan Hitung Hewan. Dengarkan suara pemandu lalu pilih jawaban yang paling tepat.',
    ),
    _HelpFaqItem(
      icon: Icons.school_rounded,
      color: Color(0xFFF59E0B),
      question: 'Bagaimana cara bergabung ke kelas guru?',
      answer:
          'Buka tab Profil, pilih menu Kelas di bagian Pengaturan, lalu masukkan kode kelas yang diberikan oleh gurumu.',
    ),
    _HelpFaqItem(
      icon: Icons.volume_up_rounded,
      color: Color(0xFF3B82F6),
      question: 'Kenapa suara atau musik tidak terdengar?',
      answer:
          'Pastikan volume perangkat tidak dalam mode senyap dan toggle Suara serta Musik di halaman Profil dalam keadaan aktif.',
    ),
  ];

  int? _expandedIndex = 0;

  Future<void> _copySupportEmail() async {
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Email $_supportEmail berhasil disalin'),
          backgroundColor: Color(0xFF6C42F5),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeBackground(
        child: SafeArea(
          child: Column(
            children: [
              _HelpHeader(onBack: () => Navigator.of(context).pop()),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      children: [
                        const _HelpHeroCard(),
                        const SizedBox(height: 18),
                        const Padding(
                          padding: EdgeInsets.only(left: 4, bottom: 10),
                          child: Text(
                            'Pertanyaan Umum',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E1B4B),
                            ),
                          ),
                        ),
                        for (var i = 0; i < _faqItems.length; i++) ...[
                          _HelpFaqCard(
                            item: _faqItems[i],
                            expanded: _expandedIndex == i,
                            onTap: () {
                              setState(() {
                                _expandedIndex =
                                    _expandedIndex == i ? null : i;
                              });
                            },
                          ),
                          if (i < _faqItems.length - 1)
                            const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 20),
                        _HelpContactCard(
                          email: _supportEmail,
                          onCopy: _copySupportEmail,
                        ),
                      ],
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

class _HelpHeader extends StatelessWidget {
  const _HelpHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: 'Kembali',
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 30,
              color: Color(0xFF1E1B4B),
            ),
          ),
          const Expanded(
            child: Text(
              'Pusat Bantuan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E1B4B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpHeroCard extends StatelessWidget {
  const _HelpHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C42F5), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x336C42F5),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.help_outline_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ada yang bisa dibantu?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Temukan panduan cepat bermain dan belajar di SKETCHOO.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFEDE9FE),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpFaqItem {
  const _HelpFaqItem({
    required this.icon,
    required this.color,
    required this.question,
    required this.answer,
  });

  final IconData icon;
  final Color color;
  final String question;
  final String answer;
}

class _HelpFaqCard extends StatelessWidget {
  const _HelpFaqCard({
    required this.item,
    required this.expanded,
    required this.onTap,
  });

  final _HelpFaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(item.icon, color: item.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.question,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E1B4B),
                      ),
                    ),
                  ),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF6B558B),
                  ),
                ],
              ),
              if (expanded) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 48),
                  child: Text(
                    item.answer,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4C3F6E),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HelpContactCard extends StatelessWidget {
  const _HelpContactCard({
    required this.email,
    required this.onCopy,
  });

  final String email;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5DEFF)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF3EEFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.mail_outline_rounded,
              color: Color(0xFF6C42F5),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masih butuh bantuan?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hubungi kami di $email',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF6B558B),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onCopy,
            child: const Text(
              'Salin',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF6C42F5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
