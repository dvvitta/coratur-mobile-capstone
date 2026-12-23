import 'dart:ui';

import '../constants/breakpoints.dart';

/// Tiga mode tata letak aplikasi.
///
/// - [portrait]: HP atau tablet dalam posisi berdiri.
/// - [phoneLandscape]: HP yang diputar ke landscape (lebar < 960).
/// - [tabletLandscape]: tablet/layar lebar dalam posisi landscape.
enum AppLayoutMode { portrait, phoneLandscape, tabletLandscape }

extension AppLayoutModeX on AppLayoutMode {
  bool get isLandscape => this != AppLayoutMode.portrait;

  bool get isTablet => this == AppLayoutMode.tabletLandscape;
}

/// Menentukan mode tata letak dari ukuran area yang tersedia.
///
/// HP landscape tetap mendapat layout landscape tersendiri, bukan layout
/// portrait yang direntangkan. Tablet/ layar lebar memakai layout landscape
/// penuh bila lebarnya sudah mencapai [Breakpoints.expanded].
AppLayoutMode resolveAppLayoutMode(Size size) {
  if (size.width <= size.height) {
    return AppLayoutMode.portrait;
  }
  if (size.width >= Breakpoints.expanded) {
    return AppLayoutMode.tabletLandscape;
  }
  return AppLayoutMode.phoneLandscape;
}
