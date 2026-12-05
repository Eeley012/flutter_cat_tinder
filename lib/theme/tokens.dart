import 'package:flutter/material.dart';

abstract final class AppColors {
  static const lightBackground = Color(0xFFFAF7F2);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightChip = Color(0xFFF2EDE6);
  static const lightBorder = Color(0xFFE6DFD5);
  static const lightTextPrimary = Color(0xFF1E1C19);
  static const lightTextSecondary = Color(0xFF6B6560);
  static const lightSkip = Color(0xFF8C857D);

  /// Темнее макетного #D9654E: тот давал контраст 3.55 : 1 при норме
  /// 4.5 : 1 (Р8).
  static const lightAccent = Color(0xFFB04630);

  static const darkBackground = Color(0xFF15171B);
  static const darkCard = Color(0xFF1E2126);
  static const darkChip = Color(0xFF262A30);
  static const darkBorder = Color(0xFF2F343B);
  static const darkTextPrimary = Color(0xFFE8EAED);
  static const darkTextSecondary = Color(0xFF9AA0A6);
  static const darkSkip = Color(0xFF8A9099);
  static const darkAccent = Color(0xFFFF8A75);
}

/// Свои роли вместо `surfaceContainer*`: в светлой теме карточка светлее
/// фона, и лестница поверхностей Material 3 перевёрнута.
@immutable
class AppPalette {
  const AppPalette._({
    required this.card,
    required this.chip,
    required this.border,
    required this.skip,
  });

  final Color card;
  final Color chip;
  final Color border;
  final Color skip;

  static const _light = AppPalette._(
    card: AppColors.lightCard,
    chip: AppColors.lightChip,
    border: AppColors.lightBorder,
    skip: AppColors.lightSkip,
  );

  static const _dark = AppPalette._(
    card: AppColors.darkCard,
    chip: AppColors.darkChip,
    border: AppColors.darkBorder,
    skip: AppColors.darkSkip,
  );

  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? _light : _dark;
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const card = 20.0;
  static const tile = 14.0;
  static const pill = 999.0;
}

abstract final class AppSizes {
  static const actionButton = 66.0;
  static const breedTile = 72.0;
  static const narrowScreenWidth = 320.0;
}
