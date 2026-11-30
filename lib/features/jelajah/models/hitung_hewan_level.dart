class HitungHewanLevel {
  const HitungHewanLevel({
    required this.id,
    this.animalName = 'hewan',
    required this.background,
    required this.correctAnswer,
    required this.options,
  });

  final String id;
  final String animalName;
  final String background;
  final int correctAnswer;
  final List<int> options;
}

/// Soal statis FE dengan jumlah hewan dan opsi yang sesuai gambar visual:
/// - Bebek: 5 ekor di kolam -> opsi [4, 5, 6], jawaban 5
/// - Kucing: 2 ekor (oranye belang + abu-abu) -> opsi [1, 2, 3], jawaban 2
/// - Ikan: 3 ekor (badut oranye + kuning + biru) -> opsi [2, 3, 4], jawaban 3
/// - Kelinci: 4 ekor (wortel + cokelat + lompat + ngintip) -> opsi [3, 4, 5], jawaban 4
const hitungHewanLevels = [
  HitungHewanLevel(
    id: 'bebek',
    animalName: 'bebek',
    background: 'assets/hitung_hewan/bebek.png',
    correctAnswer: 5,
    options: [4, 5, 6],
  ),
  HitungHewanLevel(
    id: 'kucing',
    animalName: 'kucing',
    background: 'assets/hitung_hewan/Kucing.png',
    correctAnswer: 2,
    options: [1, 2, 3],
  ),
  HitungHewanLevel(
    id: 'ikan',
    animalName: 'ikan',
    background: 'assets/hitung_hewan/ikan.png',
    correctAnswer: 3,
    options: [2, 3, 4],
  ),
  HitungHewanLevel(
    id: 'kelinci',
    animalName: 'kelinci',
    background: 'assets/hitung_hewan/kelinci.png',
    correctAnswer: 4,
    options: [3, 4, 5],
  ),
];
