import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../services/sfx_service.dart';

/// Memberi suara klik pada semua yang bisa diketuk di bawahnya, jadi tiap
/// tombol tidak perlu memutar suara sendiri. Geseran, goresan gambar, area
/// kosong, dan tombol nonaktif tetap sunyi.
class TapSoundScope extends StatefulWidget {
  const TapSoundScope({super.key, required this.child});

  final Widget child;

  @override
  State<TapSoundScope> createState() => _TapSoundScopeState();
}

class _TapSoundScopeState extends State<TapSoundScope> {
  /// Posisi awal jari yang menyentuh sesuatu yang bisa diketuk.
  final Map<int, Offset> _downs = {};

  void _onDown(PointerDownEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    if (result.path.any((entry) => _isTappable(entry.target))) {
      _downs[event.pointer] = event.position;
    }
  }

  /// GestureDetector dan InkWell memasang aksi ketuk di semantics hanya saat
  /// aktif.
  static bool _isTappable(HitTestTarget target) => switch (target) {
    RenderSemanticsGestureHandler(:final onTap) => onTap != null,
    RenderSemanticsAnnotations(:final properties) => properties.onTap != null,
    _ => false,
  };

  void _onMove(PointerMoveEvent event) {
    final down = _downs[event.pointer];
    if (down != null && (event.position - down).distance > kTouchSlop) {
      _downs.remove(event.pointer);
    }
  }

  void _onUp(PointerUpEvent event) {
    if (_downs.remove(event.pointer) != null) SfxService.instance.playTap();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    onPointerMove: _onMove,
    onPointerUp: _onUp,
    onPointerCancel: (event) => _downs.remove(event.pointer),
    child: widget.child,
  );
}

/// Memutar [sfx] sekali saat muncul, untuk popup dan halaman hasil.
class SfxOnAppear extends StatefulWidget {
  const SfxOnAppear({super.key, required this.sfx, required this.child});

  final Sfx sfx;
  final Widget child;

  @override
  State<SfxOnAppear> createState() => _SfxOnAppearState();
}

class _SfxOnAppearState extends State<SfxOnAppear> {
  @override
  void initState() {
    super.initState();
    SfxService.instance.play(widget.sfx);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
