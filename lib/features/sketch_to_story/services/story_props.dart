/// Cara benda ditempatkan di panggung.
enum StoryPropPlace {
  /// Berdiri di tanah.
  ground,

  /// Berdiri di tanah dan lebih besar, misalnya pohon atau rumah.
  big,

  /// Selalu di udara.
  air,
}

/// Benda yang disebut dalam cerita dan bisa muncul di panggung.
class StoryProp {
  const StoryProp(this.emoji, this.words, [this.place = StoryPropPlace.ground]);

  final String emoji;

  /// Kata dalam cerita, dipisah `|`.
  final String words;
  final StoryPropPlace place;
}

const _air = StoryPropPlace.air;
const _big = StoryPropPlace.big;

/// Hanya emoji lama (2018 ke bawah) supaya tampil juga di HP lama.
///
/// Kata bermakna ganda sengaja tidak ada, misalnya "hati" (baik hati).
const _catalog = [
  // Makanan
  StoryProp('🥕', 'wortel'),
  StoryProp('🍎', 'apel'),
  StoryProp('🍌', 'pisang'),
  StoryProp('🍊', 'jeruk'),
  StoryProp('🍇', 'anggur'),
  StoryProp('🍓', 'stroberi|strawberry'),
  StoryProp('🍉', 'semangka'),
  StoryProp('🍍', 'nanas'),
  StoryProp('🥭', 'mangga'),
  StoryProp('🍒', 'ceri|buah beri|beri'),
  StoryProp('🥥', 'kelapa'),
  StoryProp('🍅', 'tomat'),
  StoryProp('🌽', 'jagung'),
  StoryProp('🥦', 'brokoli|sayur|sayuran'),
  StoryProp('🥜', 'kacang'),
  StoryProp('🍄', 'jamur'),
  StoryProp('🍞', 'roti'),
  StoryProp('🧀', 'keju'),
  StoryProp('🥚', 'telur'),
  StoryProp('🍚', 'nasi'),
  StoryProp('🍰', 'kue'),
  StoryProp('🎂', 'kue ulang tahun|ulang tahun'),
  StoryProp('🍩', 'donat'),
  StoryProp('🍪', 'biskuit'),
  StoryProp('🍬', 'permen'),
  StoryProp('🍫', 'cokelat|coklat'),
  StoryProp('🍦', 'es krim'),
  StoryProp('🍯', 'madu'),
  StoryProp('🥛', 'susu'),
  StoryProp('🦴', 'tulang'),
  // Hewan
  StoryProp('🐱', 'kucing'),
  StoryProp('🐶', 'anjing'),
  StoryProp('🐰', 'kelinci'),
  StoryProp('🐻', 'beruang'),
  StoryProp('🐼', 'panda'),
  StoryProp('🐯', 'harimau'),
  StoryProp('🦁', 'singa'),
  StoryProp('🐘', 'gajah', _big),
  StoryProp('🦒', 'jerapah', _big),
  StoryProp('🐵', 'monyet'),
  StoryProp('🦊', 'rubah'),
  StoryProp('🐭', 'tikus'),
  StoryProp('🐿️', 'tupai'),
  StoryProp('🦔', 'landak'),
  StoryProp('🐮', 'sapi'),
  StoryProp('🐐', 'kambing'),
  StoryProp('🐑', 'domba'),
  StoryProp('🐴', 'kuda'),
  StoryProp('🐔', 'ayam'),
  StoryProp('🐥', 'anak ayam'),
  StoryProp('🦆', 'bebek|itik'),
  StoryProp('🐧', 'penguin|pinguin'),
  StoryProp('🐸', 'katak|kodok'),
  StoryProp('🐢', 'kura-kura|penyu'),
  StoryProp('🐌', 'siput'),
  StoryProp('🐜', 'semut'),
  StoryProp('🐞', 'kepik'),
  StoryProp('🐛', 'ulat'),
  StoryProp('🐟', 'ikan|ikan asin'),
  StoryProp('🐳', 'paus'),
  StoryProp('🐬', 'lumba-lumba'),
  StoryProp('🐙', 'gurita'),
  StoryProp('🦀', 'kepiting'),
  StoryProp('🐚', 'kerang'),
  StoryProp('🐦', 'burung', _air),
  StoryProp('🦉', 'burung hantu', _air),
  StoryProp('🦋', 'kupu-kupu', _air),
  StoryProp('🐝', 'lebah', _air),
  StoryProp('🐉', 'naga', _big),
  StoryProp('🦕', 'dinosaurus|dino', _big),
  StoryProp('🦄', 'unicorn'),
  // Alam
  StoryProp('🌳', 'pohon|pepohonan', _big),
  StoryProp('🌴', 'pohon kelapa', _big),
  StoryProp('🌸', 'bunga|bunga-bunga'),
  StoryProp('🌻', 'bunga matahari'),
  StoryProp('🌹', 'mawar|bunga mawar'),
  StoryProp('🍃', 'daun|dedaunan', _air),
  StoryProp('🌱', 'benih|bibit|tunas'),
  StoryProp('🌈', 'pelangi', _air),
  StoryProp('⭐', 'bintang', _air),
  StoryProp('🌙', 'bulan sabit|rembulan|cahaya bulan', _air),
  StoryProp('⛄', 'salju|manusia salju'),
  // Benda
  StoryProp('🎁', 'hadiah|kado|kejutan'),
  StoryProp('🎈', 'balon', _air),
  StoryProp('🎉', 'pesta|merayakan|perayaan'),
  StoryProp('⚽', 'bola'),
  StoryProp('🧸', 'boneka'),
  StoryProp('🎨', 'cat warna|melukis|lukisan'),
  StoryProp('🖍️', 'krayon|crayon'),
  StoryProp('✏️', 'pensil'),
  StoryProp('📚', 'buku'),
  StoryProp('🎒', 'tas|ransel'),
  StoryProp('🎩', 'topi'),
  StoryProp('👑', 'mahkota'),
  StoryProp('☂️', 'payung'),
  StoryProp('👟', 'sepatu'),
  StoryProp('🔑', 'kunci'),
  StoryProp('🗺️', 'peta'),
  StoryProp('💎', 'permata|berlian|kristal|harta karun'),
  StoryProp('💌', 'surat'),
  StoryProp('🔦', 'senter'),
  StoryProp('🎵', 'musik|bernyanyi|lagu|nyanyian', _air),
  StoryProp('🎸', 'gitar'),
  StoryProp('🥁', 'drum|gendang'),
  StoryProp('🎺', 'terompet'),
  StoryProp('🏆', 'piala'),
  // Tempat dan kendaraan
  StoryProp('🏠', 'rumah', _big),
  StoryProp('🏰', 'istana|kastil', _big),
  StoryProp('🏫', 'sekolah', _big),
  StoryProp('⛺', 'tenda', _big),
  StoryProp('🚗', 'mobil'),
  StoryProp('🚌', 'bus', _big),
  StoryProp('🚚', 'truk', _big),
  StoryProp('🚂', 'kereta|kereta api', _big),
  StoryProp('🚲', 'sepeda'),
  StoryProp('⛵', 'perahu|kapal', _big),
  StoryProp('✈️', 'pesawat|pesawat terbang', _air),
  StoryProp('🚀', 'roket', _air),
  StoryProp('🛸', 'ufo', _air),
  StoryProp('🤖', 'robot'),
  StoryProp('👽', 'alien'),
  StoryProp('🧚', 'peri'),
];

/// Kata yang lebih panjang dicoba lebih dulu, jadi "bunga matahari" tidak
/// terbaca sebagai "bunga".
final List<(RegExp, StoryProp)> _matchers = () {
  final entries = [
    for (final prop in _catalog)
      for (final word in prop.words.split('|')) (word, prop),
  ]..sort((a, b) => b.$1.length.compareTo(a.$1.length));
  return [
    for (final (word, prop) in entries)
      (
        RegExp(
          '(?<![a-z-])${RegExp.escape(word)}(?:-$word)?(?:nya|ku|mu)?(?![a-z-])',
        ),
        prop,
      ),
  ];
}();

/// Benda yang disebut di [text], urut sesuai kemunculannya.
///
/// [mainCharacter] adalah gambar anak itu sendiri, jadi tidak dimunculkan
/// dua kali.
List<StoryProp> storyPropsIn(
  String text, {
  String mainCharacter = '',
  int limit = 3,
}) {
  final own = mainCharacter.isEmpty
      ? const <StoryProp>[]
      : storyPropsIn(mainCharacter, limit: 10);
  var remaining = text.toLowerCase();
  final found = <(int, StoryProp)>[];
  for (final (pattern, prop) in _matchers) {
    final match = pattern.firstMatch(remaining);
    if (match == null) continue;
    // Dikosongkan tanpa mengubah posisi kata lain.
    remaining = remaining.replaceAllMapped(
      pattern,
      (match) => ' ' * match[0]!.length,
    );
    if (own.contains(prop) || found.any((item) => item.$2 == prop)) continue;
    found.add((match.start, prop));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, prop) in found.take(limit)) prop];
}
