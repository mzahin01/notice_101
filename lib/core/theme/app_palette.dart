import 'package:flutter/painting.dart';

/// Raw colours. Only the theme files read these; widgets ask the theme.
///
/// The four brief colours come first. Everything below them is a shade of one
/// of the four, chosen so that text keeps at least 4.5:1 contrast.
abstract final class AppPalette {
  // The brief's palette.
  static const Color cyan = Color(0xFF0891B2);
  static const Color mist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color red = Color(0xFFE5484D);

  // Light-mode shades.
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF4F8FA); // mist, nearly white
  static const Color cyanDeep = Color(
    0xFF0B6E86,
  ); // cyan darkened: 5.3:1 on mist
  static const Color slate = Color(0xFF5B6E77); // ink lightened: 5:1 on canvas
  static const Color line = Color(0xFFD5E2E7);
  static const Color redDeep = Color(
    0xFFC62F35,
  ); // red darkened: 5.4:1 on white
  static const Color redMist = Color(0xFFFCE8E8);
  static const Color skeletonLight = Color(0xFFDDE6EA);

  // Dark-mode shades.
  static const Color inkRaised = Color(0xFF16323F);
  static const Color inkTint = Color(0xFF173E4D); // ink + a little cyan
  static const Color cyanBright = Color(0xFF22B8D9);
  static const Color cyanPale = Color(0xFF67D4EC); // 6.7:1 on inkTint
  static const Color fog = Color(0xFFA9BCC4); // 6.8:1 on inkRaised
  static const Color lineDark = Color(0xFF2A4754);
  static const Color redSoft = Color(0xFFFF8589);
  static const Color redInk = Color(0xFF3A1F24);
  static const Color skeletonDark = Color(0xFF24414E);
}
