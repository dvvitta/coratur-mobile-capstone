/// Breakpoint layout. Nilai ini TBD sampai diuji pada viewport nyata.
abstract final class Breakpoints {
  static const double compact = 600;

  /// Lebar minimum untuk layout landscape dua kolom saat perangkat diputar.
  static const double landscape = 640;

  /// Lebar mulai layout Home memakai komposisi landscape penuh.
  static const double expanded = 960;

  static const double medium = 1024;
}
