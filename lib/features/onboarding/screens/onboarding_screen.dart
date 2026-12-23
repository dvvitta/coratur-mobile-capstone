import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/breakpoints.dart';
import '../controllers/onboarding_controller.dart';
import '../models/onboarding_page_data.dart';
import '../widgets/onboarding_page_content.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.controller = const OnboardingController(),
  });

  final OnboardingController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  var _index = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int index) {
    return _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _finish() {
    Navigator.of(context)
        .pushReplacementNamed(widget.controller.completedRoute);
  }

  void _onLanjut() {
    if (widget.controller.isLastPage(_index)) {
      _finish();
      return;
    }
    _goToPage(_index + 1);
  }

  void _onSkip() => _finish();

  Widget _buildPageIndicator(int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x226C42F5),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        '${_index + 1}/$totalPages',
        style: const TextStyle(
          color: Color(0xFF7548F5),
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildActions({
    double buttonHeight = 54,
    double skipGap = 20,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8156FA), Color(0xFF6E41F3)],
              ),
              borderRadius: BorderRadius.circular(buttonHeight / 2),
            ),
            child: SizedBox(
              width: double.infinity,
              height: buttonHeight,
              child: FilledButton(
                key: const Key('onboarding_next'),
                onPressed: _onLanjut,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(buttonHeight / 2),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Selanjutnya'),
              ),
            ),
          ),
        ),
        SizedBox(height: skipGap),
        TextButton(
          key: const Key('onboarding_skip'),
          onPressed: _onSkip,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF7548F5),
            minimumSize: const Size(80, 40),
            textStyle: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Lewati'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = OnboardingPages.pages;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop || _index == 0) {
            return;
          }
          _goToPage(_index - 1);
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, outerConstraints) {
                final isLandscape =
                    outerConstraints.maxWidth > outerConstraints.maxHeight &&
                    outerConstraints.maxHeight < 520;

                if (isLandscape) {
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: pages.length,
                                  onPageChanged: (index) {
                                    setState(() => _index = index);
                                  },
                                  itemBuilder: (context, index) {
                                    return OnboardingPageContent(
                                      page: pages[index],
                                    );
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 6,
                              child: Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFF3ECFF),
                                      Color(0xFFFFFFFF),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.horizontal(
                                    left: Radius.circular(36),
                                  ),
                                ),
                                padding: const EdgeInsets.fromLTRB(
                                  28,
                                  48,
                                  28,
                                  20,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      pages[_index].title,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF2B1E70),
                                        fontSize: 23,
                                        height: 1.2,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      pages[_index].body,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF2B1E70),
                                        fontSize: 13.5,
                                        height: 1.38,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _buildActions(buttonHeight: 46),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 18,
                        child: _buildPageIndicator(pages.length),
                      ),
                    ],
                  );
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.compact,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final h = constraints.maxHeight;
                        final cloudTop = h * 0.445;
                        final compactV = h < 720;

                        return Stack(
                          children: [
                            // ── Ilustrasi + glow di belakang awan ──────────
                            Positioned(
                              top: h * 0.085,
                              left: 0,
                              right: 0,
                              height: h * 0.44,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: pages.length,
                                onPageChanged: (index) {
                                  setState(() => _index = index);
                                },
                                itemBuilder: (context, index) {
                                  return OnboardingPageContent(
                                    page: pages[index],
                                  );
                                },
                              ),
                            ),

                            // ── Awan lavender-ke-putih di bawah karakter ───
                            Positioned(
                              top: cloudTop,
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: CustomPaint(
                                painter: _OnboardingCloudPainter(),
                              ),
                            ),

                            // ── Aksen awan lembut di sudut bawah ───────────
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: h * 0.14,
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _BottomCloudAccentsPainter(),
                                ),
                              ),
                            ),

                            // ── Pill indikator halaman (1/4) di kanan atas ─
                            Positioned(
                              top: 16,
                              right: 22,
                              child: _buildPageIndicator(pages.length),
                            ),

                            // ── Konten teks & tombol di dalam awan ─────────
                            Positioned(
                              top: cloudTop + (compactV ? 44 : 68),
                              left: 26,
                              right: 26,
                              bottom: 12,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Text(
                                      pages[_index].title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: const Color(0xFF2D2175),
                                        fontSize: compactV ? 26 : 31,
                                        height: 1.2,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: compactV ? 8 : 12),
                                    Text(
                                      pages[_index].body,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: const Color(0xFF2D2175),
                                        fontSize: compactV ? 14.5 : 16.5,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: compactV ? 16 : 56),
                                    _buildActions(
                                      buttonHeight: compactV ? 48 : 54,
                                      skipGap: compactV ? 8 : 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingCloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    var path = Path()..addRect(Rect.fromLTWH(0, 66, w, h - 66));

    final puffs = [
      Rect.fromCircle(center: Offset(w * 0.08, 66), radius: w * 0.16),
      Rect.fromCircle(center: Offset(w * 0.27, 56), radius: w * 0.17),
      Rect.fromCircle(center: Offset(w * 0.46, 54), radius: w * 0.16),
      Rect.fromCircle(center: Offset(w * 0.72, 40), radius: w * 0.23),
      Rect.fromCircle(center: Offset(w * 0.96, 66), radius: w * 0.17),
    ];

    for (final puff in puffs) {
      path = Path.combine(
        PathOperation.union,
        path,
        Path()..addOval(puff),
      );
    }

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE3D5FF),
          Color(0xFFF3ECFF),
          Color(0xFFFFFFFF),
        ],
        stops: [0.0, 0.38, 0.72],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BottomCloudAccentsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final puffs = [
      Rect.fromCircle(center: Offset(w * 0.01, h * 0.76), radius: w * 0.15),
      Rect.fromCircle(center: Offset(w * 0.14, h * 0.92), radius: w * 0.14),
      Rect.fromCircle(center: Offset(w * 0.28, h * 1.04), radius: w * 0.13),
      Rect.fromCircle(center: Offset(w * 0.99, h * 0.68), radius: w * 0.16),
      Rect.fromCircle(center: Offset(w * 0.85, h * 0.88), radius: w * 0.15),
      Rect.fromCircle(center: Offset(w * 0.69, h * 1.03), radius: w * 0.14),
    ];

    var path = Path();
    for (final puff in puffs) {
      path = Path.combine(
        PathOperation.union,
        path,
        Path()..addOval(puff),
      );
    }

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEDE4FF),
          Color(0xFFF7F2FF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
