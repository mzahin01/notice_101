import 'package:flutter/widgets.dart';

/// Spacing on a 4 pt grid. Feature widgets never use bare numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Smallest touch target the app allows.
  static const double minTouch = 48;

  /// Side of the square icon tile on a notice card.
  static const double iconTile = 40;

  /// Diameter of the unread dot.
  static const double dot = 8;

  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets card = EdgeInsets.all(md);
}
