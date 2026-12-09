import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_palette.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

/// Light and dark [ThemeData], both built from the four brief colours.
abstract final class AppTheme {
  static ThemeData get light => _build(
    colors: AppColors.light,
    scheme: const ColorScheme.light(
      primary: AppPalette.cyanDeep,
      onPrimary: AppPalette.white,
      primaryContainer: AppPalette.mist,
      onPrimaryContainer: AppPalette.ink,
      secondary: AppPalette.cyan,
      onSecondary: AppPalette.ink,
      surface: AppPalette.canvas,
      onSurface: AppPalette.ink,
      onSurfaceVariant: AppPalette.slate,
      outline: AppPalette.line,
      error: AppPalette.redDeep,
      onError: AppPalette.white,
      inverseSurface: AppPalette.ink,
      onInverseSurface: AppPalette.mist,
      inversePrimary: AppPalette.cyanPale,
    ),
  );

  static ThemeData get dark => _build(
    colors: AppColors.dark,
    scheme: const ColorScheme.dark(
      primary: AppPalette.cyanPale,
      onPrimary: AppPalette.ink,
      primaryContainer: AppPalette.inkTint,
      onPrimaryContainer: AppPalette.mist,
      secondary: AppPalette.cyanBright,
      onSecondary: AppPalette.ink,
      surface: AppPalette.ink,
      onSurface: AppPalette.mist,
      onSurfaceVariant: AppPalette.fog,
      outline: AppPalette.lineDark,
      error: AppPalette.redSoft,
      onError: AppPalette.ink,
      inverseSurface: AppPalette.mist,
      onInverseSurface: AppPalette.ink,
      inversePrimary: AppPalette.cyanDeep,
    ),
  );

  static ThemeData _build({
    required AppColors colors,
    required ColorScheme scheme,
  }) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: colors.canvas,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: colors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outline),
        backgroundColor: colors.card,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: base.textTheme.labelLarge?.copyWith(color: colors.text),
        secondaryLabelStyle: base.textTheme.labelLarge?.copyWith(
          color: scheme.onPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTouch * 2, AppSpacing.minTouch),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTouch, AppSpacing.minTouch),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.allMd),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.card,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.topLg),
      ),
      dividerTheme: DividerThemeData(color: colors.outline, space: 1),
    );
  }
}
