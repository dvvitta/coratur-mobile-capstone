class HistoryArtwork {
  const HistoryArtwork({
    required this.id,
    required this.title,
    required this.levelLabel,
    required this.dateLabel,
    required this.imageAssetPath,
    this.imageUrl,
    this.type,
    this.earnedStars = 3,
    this.totalStars = 3,
  });

  final String id;
  final String title;
  final String levelLabel;
  final String dateLabel;
  final String imageAssetPath;
  final String? imageUrl;

  /// Jenis riwayat di server; dipakai saat menghapus.
  final String? type;

  /// 0 untuk karya tanpa penilaian bintang; baris bintangnya disembunyikan.
  final int earnedStars;
  final int totalStars;
}
