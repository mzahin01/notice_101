import 'package:flutter/widgets.dart';

/// Corner radii. Cards use [md], chips and buttons [full].
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double full = 999;

  static const BorderRadius allSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius allMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius allFull = BorderRadius.all(Radius.circular(full));
  static const BorderRadius topLg = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}
