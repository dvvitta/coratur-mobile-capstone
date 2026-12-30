import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/history_artwork_model.dart';

/// Card karya di grid 2 kolom halaman History.
///
/// Layout: thumbnail (height fixed) → info section (judul, badge, tanggal,
/// bintang). Parent ClipRRect handle semua rounded corners
/// sehingga thumbnail tidak perlu radius sendiri.
class HistoryArtworkCard extends StatelessWidget {
  const HistoryArtworkCard({
    super.key,
    required this.artwork,
    this.onDelete,
    this.compact = false,
  });

  final HistoryArtwork artwork;

  /// Null menyembunyikan tombol hapus.
  final VoidCallback? onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 16.0 : 24.0;
    return Container(
      key: Key('history_card_${artwork.id}'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x127C4DFF),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      // ClipRRect di parent agar sudut card terpotong rapi tanpa perlu
      // ClipRRect tambahan di dalam thumbnail.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Thumbnail ───────────────────────────────────────────────
            _Thumbnail(
              artwork: artwork,
              onDelete: onDelete,
              compact: compact,
            ),

            // ── Info section ────────────────────────────────────────────
            Padding(
              padding: compact
                  ? const EdgeInsets.fromLTRB(10, 6, 10, 8)
                  : const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artwork.title,
                    style: TextStyle(
                      fontSize: compact ? 13 : 15,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E1B4B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: compact ? 3 : 5),
                  _LevelBadge(label: artwork.levelLabel, compact: compact),
                  SizedBox(height: compact ? 3 : 5),
                  _DateRow(label: artwork.dateLabel, compact: compact),
                  if (artwork.earnedStars > 0) ...[
                    SizedBox(height: compact ? 4 : 6),
                    _StarRow(
                      earned: artwork.earnedStars,
                      total: artwork.totalStars,
                      compact: compact,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _ArtworkImage extends StatelessWidget {
  const _ArtworkImage({required this.artwork});

  final HistoryArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final url = artwork.imageUrl;
    if (url == null || url.isEmpty) return _assetCover();
    // Gambar buatan anak berupa PNG transparan: tampilkan utuh di atas kertas
    // putih. Foto unggahan boleh memenuhi kartu.
    final isDrawing = Uri.parse(url).path.toLowerCase().endsWith('.png');
    return ColoredBox(
      color: isDrawing ? Colors.white : _placeholderColor,
      child: Image.network(
        url,
        fit: isDrawing ? BoxFit.contain : BoxFit.cover,
        cacheWidth: 640,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: Color(0xFF7C4DFF),
                  ),
                ),
              ),
        errorBuilder: (_, _, _) => _assetCover(),
      ),
    );
  }

  Widget _assetCover() {
    final path = artwork.imageAssetPath;
    if (path.isEmpty) return _fallback;
    if (path.endsWith('.svg')) {
      return ColoredBox(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: SvgPicture.asset(path, fit: BoxFit.contain),
        ),
      );
    }
    return ColoredBox(
      color: _placeholderColor,
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback,
      ),
    );
  }

  static const _placeholderColor = Color(0xFFEDE9FF);

  static const _fallback = ColoredBox(
    color: _placeholderColor,
    child: Center(
      child: Icon(
        Icons.image_not_supported_rounded,
        color: Color(0xFFB0A8D9),
        size: 36,
      ),
    ),
  );
}

/// Thumbnail dengan padding inset dan seluruh sudut rounded seperti desain target.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.artwork,
    this.onDelete,
    this.compact = false,
  });
  final HistoryArtwork artwork;
  final VoidCallback? onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = compact ? 12.0 : 18.0;
    final inset = compact ? 8.0 : 12.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: SizedBox(
              height: compact ? 74 : 112,
              width: double.infinity,
              child: _ArtworkImage(artwork: artwork),
            ),
          ),
          if (onDelete case final onDelete?)
            Positioned(
              top: 0,
              right: 0,
              child: _DeleteButton(
                key: Key('history_delete_${artwork.id}'),
                onTap: onDelete,
              ),
            ),
        ],
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Hapus karya',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // Area sentuh lebih besar daripada lingkarannya.
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: Color(0xFFE11D48),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.close_rounded, color: Colors.white, size: 19),
        ),
      ),
    ),
  );
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.label, this.compact = false});
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEBFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 9.5 : 10,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF5B21B6),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, this.compact = false});
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: compact ? 10.5 : 11.5,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8B84A8),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({
    required this.earned,
    required this.total,
    this.compact = false,
  });
  final int earned;
  final int total;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        return Padding(
          padding: const EdgeInsets.only(right: 3),
          child: Icon(
            Icons.star_rounded,
            size: compact ? 14 : 16,
            color: i < earned
                ? const Color(0xFFFFB800)
                : const Color(0xFFE2E0F5),
          ),
        );
      }),
    );
  }
}
