/// Satu stage puzzle Susun Gambar: gambar persegi yang dipotong jadi
/// [rows] x [columns] kepingan.
class SusunGambarLevel {
  const SusunGambarLevel({
    required this.id,
    required this.animalName,
    required this.image,
    required this.rows,
    required this.columns,
  });

  final String id;
  final String animalName;
  final String image;
  final int rows;
  final int columns;

  int get pieceCount => rows * columns;
}

/// Urutan dan `id` harus sama dengan `susunGambarStages`. `animalName` juga
/// dipakai untuk mencocokkan soal backend (contoh prompt: "Susun puzzle bebek").
const susunGambarLevels = [
  SusunGambarLevel(
    id: 'bebek',
    animalName: 'bebek',
    image: 'assets/puzzle/bebek.png',
    rows: 2,
    columns: 2,
  ),
  SusunGambarLevel(
    id: 'panda',
    animalName: 'panda',
    image: 'assets/puzzle/panda.png',
    rows: 2,
    columns: 2,
  ),
  SusunGambarLevel(
    id: 'dinosaurus',
    animalName: 'dinosaurus',
    image: 'assets/puzzle/dinosaurus.png',
    rows: 3,
    columns: 2,
  ),
  SusunGambarLevel(
    id: 'rubah',
    animalName: 'rubah',
    image: 'assets/puzzle/rubah.png',
    rows: 3,
    columns: 3,
  ),
];
