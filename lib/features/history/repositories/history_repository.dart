import '../models/history_artwork_model.dart';

abstract interface class HistoryRepository {
  Future<List<HistoryArtwork>> fetchHistory();

  /// Menghapus satu karya dari History. Bintang dan EXP tidak berubah.
  Future<void> deleteItem(HistoryArtwork artwork);

  Future<void> deleteAll();
}
