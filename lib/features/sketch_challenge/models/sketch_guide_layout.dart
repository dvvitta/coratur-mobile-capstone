import 'dart:math' as math;
import 'dart:ui';

import 'sketch_challenge_models.dart';

/// Menghitung kotak panduan yang benar-benar dipakai [SvgPicture] dengan
/// `BoxFit.contain`, lalu memetakan coretan anak ke koordinat template
/// backend.
///
/// Semua aset panduan memakai `viewBox="0 0 600 650"`. Normalisasi memakai
/// lebar panduan (600) untuk kedua sumbu, sama seperti generator template
/// backend, sehingga jarak tetap isotropis.
class SketchGuideLayout {
  const SketchGuideLayout({
    required this.boardSize,
    this.padding = guidePadding,
    this.designSize = guideDesignSize,
  });

  static const double guidePadding = 12;
  static const Size guideDesignSize = Size(600, 650);

  static const double _minPointDistance = 0.0035; // ~2 px pada panduan 600 px
  static const int _maxPointsPerStroke = 400;
  static const int _maxTotalPoints = 2500;

  final Size boardSize;
  final double padding;
  final Size designSize;

  /// Kotak tempat gambar panduan benar-benar digambar di dalam board.
  Rect get guideRect {
    final innerWidth = boardSize.width - padding * 2;
    final innerHeight = boardSize.height - padding * 2;
    if (innerWidth <= 0 || innerHeight <= 0) return Rect.zero;

    final scale = math.min(
      innerWidth / designSize.width,
      innerHeight / designSize.height,
    );
    final width = designSize.width * scale;
    final height = designSize.height * scale;

    return Rect.fromLTWH(
      padding + (innerWidth - width) / 2,
      padding + (innerHeight - height) / 2,
      width,
      height,
    );
  }

  /// Ubah titik board menjadi koordinat template (0–1 pada sumbu x).
  Offset normalize(Offset point) {
    final rect = guideRect;
    if (rect.width <= 0) return Offset.zero;
    return Offset(
      (point.dx - rect.left) / rect.width,
      (point.dy - rect.top) / rect.width,
    );
  }

  /// Ubah seluruh coretan menjadi payload ringkas untuk backend.
  ///
  /// Titik yang terlalu rapat dibuang dan jumlah titik dibatasi agar body
  /// request tetap kecil. Ini tidak mengubah bentuk secara berarti karena
  /// toleransi penilaian jauh lebih besar daripada jarak antar titik.
  List<SketchTrace> normalizeLines(List<DrawnLine> lines) {
    final rect = guideRect;
    if (rect.width <= 0) return const [];

    final traces = <SketchTrace>[];
    var totalPoints = 0;

    for (final line in lines) {
      final points = <List<double>>[];
      Offset? previous;

      for (final raw in line.points) {
        final normalized = Offset(
          (raw.dx - rect.left) / rect.width,
          (raw.dy - rect.top) / rect.width,
        );
        if (!normalized.dx.isFinite || !normalized.dy.isFinite) continue;
        if (previous != null &&
            (normalized - previous).distance < _minPointDistance) {
          continue;
        }
        points.add([_round(normalized.dx), _round(normalized.dy)]);
        previous = normalized;
      }

      if (points.length < 2) continue;
      final remaining = _maxTotalPoints - totalPoints;
      if (remaining < 2) break;

      final capped = _capPoints(
        points,
        math.min(_maxPointsPerStroke, remaining),
      );
      traces.add(SketchTrace(capped));
      totalPoints += capped.length;
    }

    return traces;
  }

  static double _round(double value) => (value * 10000).roundToDouble() / 10000;

  static List<List<double>> _capPoints(
    List<List<double>> points,
    int maxPoints,
  ) {
    if (points.length <= maxPoints) return points;
    if (maxPoints < 2) return points.sublist(0, maxPoints);

    final capped = <List<double>>[];
    final step = (points.length - 1) / (maxPoints - 1);
    for (var i = 0; i < maxPoints; i += 1) {
      capped.add(points[(i * step).round()]);
    }
    return capped;
  }
}
