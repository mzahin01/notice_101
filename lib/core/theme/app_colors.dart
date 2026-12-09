import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';

/// Colours by role, resolved per brightness.
///
/// Material's [ColorScheme] covers buttons and chips. The roles it has no slot
/// for (unread tint, quiet text, skeleton) live here, so widgets never branch
/// on light or dark themselves.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.card,
    required this.unreadCard,
    required this.unreadAccent,
    required this.accentText,
    required this.text,
    required this.textQuiet,
    required this.outline,
    required this.iconTile,
    required this.danger,
    required this.dangerText,
    required this.dangerTile,
    required this.skeleton,
  });

  static const AppColors light = AppColors(
    canvas: AppPalette.canvas,
    card: AppPalette.white,
    unreadCard: AppPalette.mist,
    unreadAccent: AppPalette.cyan,
    accentText: AppPalette.cyanDeep,
    text: AppPalette.ink,
    textQuiet: AppPalette.slate,
    outline: AppPalette.line,
    iconTile: AppPalette.mist,
    danger: AppPalette.red,
    dangerText: AppPalette.redDeep,
    dangerTile: AppPalette.redMist,
    skeleton: AppPalette.skeletonLight,
  );

  static const AppColors dark = AppColors(
    canvas: AppPalette.ink,
    card: AppPalette.inkRaised,
    unreadCard: AppPalette.inkTint,
    unreadAccent: AppPalette.cyanBright,
    accentText: AppPalette.cyanPale,
    text: AppPalette.mist,
    textQuiet: AppPalette.fog,
    outline: AppPalette.lineDark,
    iconTile: AppPalette.inkTint,
    danger: AppPalette.redSoft,
    dangerText: AppPalette.redSoft,
    dangerTile: AppPalette.redInk,
    skeleton: AppPalette.skeletonDark,
  );

  /// Page background.
  final Color canvas;

  /// A read notice card.
  final Color card;

  /// An unread notice card: tinted so it stands out.
  final Color unreadCard;

  /// The unread dot, borders and icons. Not for small text.
  final Color unreadAccent;

  /// Teal text that passes 4.5:1, such as the "New" label.
  final Color accentText;
  final Color text;

  /// Read titles and metadata: quieter but still 4.5:1.
  final Color textQuiet;
  final Color outline;
  final Color iconTile;
  final Color danger;
  final Color dangerText;
  final Color dangerTile;
  final Color skeleton;

  @override
  AppColors copyWith({
    Color? canvas,
    Color? card,
    Color? unreadCard,
    Color? unreadAccent,
    Color? accentText,
    Color? text,
    Color? textQuiet,
    Color? outline,
    Color? iconTile,
    Color? danger,
    Color? dangerText,
    Color? dangerTile,
    Color? skeleton,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      unreadCard: unreadCard ?? this.unreadCard,
      unreadAccent: unreadAccent ?? this.unreadAccent,
      accentText: accentText ?? this.accentText,
      text: text ?? this.text,
      textQuiet: textQuiet ?? this.textQuiet,
      outline: outline ?? this.outline,
      iconTile: iconTile ?? this.iconTile,
      danger: danger ?? this.danger,
      dangerText: dangerText ?? this.dangerText,
      dangerTile: dangerTile ?? this.dangerTile,
      skeleton: skeleton ?? this.skeleton,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      card: mix(card, other.card),
      unreadCard: mix(unreadCard, other.unreadCard),
      unreadAccent: mix(unreadAccent, other.unreadAccent),
      accentText: mix(accentText, other.accentText),
      text: mix(text, other.text),
      textQuiet: mix(textQuiet, other.textQuiet),
      outline: mix(outline, other.outline),
      iconTile: mix(iconTile, other.iconTile),
      danger: mix(danger, other.danger),
      dangerText: mix(dangerText, other.dangerText),
      dangerTile: mix(dangerTile, other.dangerTile),
      skeleton: mix(skeleton, other.skeleton),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
