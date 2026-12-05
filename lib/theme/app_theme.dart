import 'package:flutter/material.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = _scheme(brightness);
    final palette = brightness == Brightness.light
        ? AppColors.lightBorder
        : AppColors.darkBorder;

    return ThemeData(
      colorScheme: scheme,
      fontFamily: _fontFamily,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme(scheme),
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: palette, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return _inter(
            size: 11,
            weight: selected ? FontWeight.w600 : FontWeight.w500,
          ).copyWith(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: _inter(
          size: 14,
          weight: FontWeight.w500,
        ).copyWith(color: scheme.onInverseSurface),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.tile)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: const StadiumBorder(),
          textStyle: _inter(size: 15, weight: FontWeight.w600),
        ),
      ),
    );
  }

  static ColorScheme _scheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final accent = isLight ? AppColors.lightAccent : AppColors.darkAccent;

    // fromSeed — ради согласованных служебных ролей; его холодно-серые
    // нейтральные поверхности перекрываются ниже.
    return ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      onPrimary: isLight ? AppColors.lightCard : AppColors.darkBackground,
      surface: isLight ? AppColors.lightBackground : AppColors.darkBackground,
      onSurface: isLight
          ? AppColors.lightTextPrimary
          : AppColors.darkTextPrimary,
      onSurfaceVariant: isLight
          ? AppColors.lightTextSecondary
          : AppColors.darkTextSecondary,
      outlineVariant: isLight ? AppColors.lightBorder : AppColors.darkBorder,
    );
  }

  static const _fontFamily = 'Inter';

  /// Inter вариативный: вес задаётся осью `wght`, а [TextStyle.fontWeight]
  /// дублируется — часть путей отрисовки смотрит только на него.
  static TextStyle _inter({
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    final primary = scheme.onSurface;
    final secondary = scheme.onSurfaceVariant;

    return TextTheme(
      headlineSmall: _inter(
        size: 28,
        weight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.56,
      ).copyWith(color: primary),
      headlineMedium: _inter(
        size: 23,
        weight: FontWeight.w600,
        letterSpacing: -0.35,
      ).copyWith(color: primary),
      titleLarge: _inter(
        size: 19,
        weight: FontWeight.w600,
        letterSpacing: -0.19,
      ).copyWith(color: primary),
      titleMedium: _inter(
        size: 16,
        weight: FontWeight.w600,
        letterSpacing: -0.16,
      ).copyWith(color: primary),
      titleSmall: _inter(
        size: 15,
        weight: FontWeight.w600,
      ).copyWith(color: primary),
      bodyLarge: _inter(
        size: 15,
        weight: FontWeight.w400,
      ).copyWith(color: primary),
      bodyMedium: _inter(
        size: 14,
        weight: FontWeight.w400,
        height: 1.55,
      ).copyWith(color: primary),
      bodySmall: _inter(
        size: 13,
        weight: FontWeight.w400,
      ).copyWith(color: secondary),
      labelLarge: _inter(
        size: 15,
        weight: FontWeight.w600,
      ).copyWith(color: primary),
      labelMedium: _inter(
        size: 13,
        weight: FontWeight.w500,
      ).copyWith(color: primary),
      labelSmall: _inter(
        size: 11,
        weight: FontWeight.w500,
        letterSpacing: 1.1,
      ).copyWith(color: secondary),
    );
  }
}
