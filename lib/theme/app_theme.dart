import 'package:flutter/material.dart';

import 'tokens.dart';

/// Светлая и тёмная темы приложения.
///
/// Какую применить, решает система: [MaterialApp.themeMode] оставлен
/// по умолчанию, то есть [ThemeMode.system].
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
        // Пилюля-индикатор под активной иконкой в макете не нужна: активность
        // показана цветом иконки и подписи.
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

    // fromSeed даёт согласованный набор служебных ролей — ошибки, контейнеры
    // акцента, инверсные поверхности, — которые иначе пришлось бы подбирать
    // руками. Но его нейтральные поверхности холодно-серые, а нам нужны
    // тёплый белый и «лунный» графит, поэтому они перекрываются ниже.
    return ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(
      primary: accent,
      // В светлой теме белый текст на терракоте даёт 5.58 : 1, в тёмной
      // тёмный текст на лососевом — 8.03 : 1. Обе пары проходят норму.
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

  /// Inter подключён одним вариативным файлом, поэтому вес задаётся осью
  /// `wght` через [FontVariation]. [TextStyle.fontWeight] проставляется тем
  /// же значением: часть виджетов и платформенных путей отрисовки смотрит
  /// только на него, и без этого полужирный текст местами остаётся обычным.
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

  /// Переопределяются только роли, которые действительно встречаются
  /// в макете. Виджеты обращаются к ним по имени и не содержат размеров
  /// шрифта в коде.
  static TextTheme _textTheme(ColorScheme scheme) {
    final primary = scheme.onSurface;
    final secondary = scheme.onSurfaceVariant;

    return TextTheme(
      // Название породы крупно: в деталях кота и в деталях породы.
      headlineSmall: _inter(
        size: 28,
        weight: FontWeight.w600,
        height: 1.1,
        letterSpacing: -0.56,
      ).copyWith(color: primary),
      // Заголовок экрана каталога.
      headlineMedium: _inter(
        size: 23,
        weight: FontWeight.w600,
        letterSpacing: -0.35,
      ).copyWith(color: primary),
      // Название приложения в строке над карточкой.
      titleLarge: _inter(
        size: 19,
        weight: FontWeight.w600,
        letterSpacing: -0.19,
      ).copyWith(color: primary),
      // Заголовок в строке «Назад», название породы в списке.
      titleMedium: _inter(
        size: 16,
        weight: FontWeight.w600,
        letterSpacing: -0.16,
      ).copyWith(color: primary),
      // Значение характеристики и счётчик лайков.
      titleSmall: _inter(
        size: 15,
        weight: FontWeight.w600,
      ).copyWith(color: primary),
      bodyLarge: _inter(
        size: 15,
        weight: FontWeight.w400,
      ).copyWith(color: primary),
      // Описание породы: межстрочный интервал выше обычного, читать легче.
      bodyMedium: _inter(
        size: 14,
        weight: FontWeight.w400,
        height: 1.55,
      ).copyWith(color: primary),
      // Вторая строка в списке пород, подписи под значениями.
      bodySmall: _inter(
        size: 13,
        weight: FontWeight.w400,
      ).copyWith(color: secondary),
      labelLarge: _inter(
        size: 15,
        weight: FontWeight.w600,
      ).copyWith(color: primary),
      // Чипы темперамента.
      labelMedium: _inter(
        size: 13,
        weight: FontWeight.w500,
      ).copyWith(color: primary),
      // Надзаголовок вроде «ПОРОДА»: разрядка компенсирует верхний регистр.
      labelSmall: _inter(
        size: 11,
        weight: FontWeight.w500,
        letterSpacing: 1.1,
      ).copyWith(color: secondary),
    );
  }
}
