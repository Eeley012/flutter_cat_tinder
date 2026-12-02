import 'package:flutter/material.dart';

/// Сырые значения палитры из docs/design.md.
///
/// Используются только слоем theme. Виджеты берут цвета из [ColorScheme]
/// и [AppPalette], чтобы смена темы работала сама и не приходилось
/// спрашивать у контекста, какая тема активна.
abstract final class AppColors {
  // Светлая: тёплый белый фон, чисто белая карточка поверх него.
  static const lightBackground = Color(0xFFFAF7F2);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightChip = Color(0xFFF2EDE6);
  static const lightBorder = Color(0xFFE6DFD5);
  static const lightTextPrimary = Color(0xFF1E1C19);
  static const lightTextSecondary = Color(0xFF6B6560);
  static const lightSkip = Color(0xFF8C857D);

  /// Терракот. Проверен на контраст: 5.22 : 1 как текст на [lightBackground]
  /// и 5.58 : 1 для белого текста на заливке этим цветом. Изначальный
  /// #D9654E давал только 3.55 : 1 и норму 4.5 : 1 не проходил — см. Р8.
  static const lightAccent = Color(0xFFB04630);

  // Тёмная: «лунный» графит, карточка на шаг светлее фона.
  static const darkBackground = Color(0xFF15171B);
  static const darkCard = Color(0xFF1E2126);
  static const darkChip = Color(0xFF262A30);
  static const darkBorder = Color(0xFF2F343B);
  static const darkTextPrimary = Color(0xFFE8EAED);
  static const darkTextSecondary = Color(0xFF9AA0A6);
  static const darkSkip = Color(0xFF8A9099);

  /// Контраст с [darkBackground] — 8.03 : 1, и столько же у тёмного текста
  /// на заливке. Поэтому в тёмной теме иконка на кнопке лайка тёмная.
  static const darkAccent = Color(0xFFFF8A75);
}

/// Цвета, для которых в [ColorScheme] нет подходящей роли.
///
/// Material 3 строит лестницу поверхностей так: в светлой теме контейнеры
/// темнее фона, в тёмной — светлее. У нас светлая тема эту лестницу
/// переворачивает (фон тёплый, а карточка чисто белая, то есть светлее),
/// поэтому роли `surfaceContainer*` подошли бы только по букве, а не по
/// смыслу. Свои четыре цвета честнее, чем перегруженные стандартные.
@immutable
class AppPalette {
  const AppPalette._({
    required this.card,
    required this.chip,
    required this.border,
    required this.skip,
  });

  /// Поверхность карточки кота и плиток.
  final Color card;

  /// Подложка чипов, скелетонов и неактивных элементов.
  final Color chip;

  /// Тонкая граница вместо тени там, где тень была бы лишней.
  final Color border;

  /// Иконка «пропустить»: намеренно нейтральная, не красная.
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

/// Шаг отступов. Любое расстояние в вёрстке берётся отсюда.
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

  /// Заведомо больше половины высоты любого элемента — даёт капсулу.
  static const pill = 999.0;
}

abstract final class AppSizes {
  /// Диаметр круглых кнопок лайка и пропуска.
  /// Минимум по доступности — 44, берём с запасом.
  static const actionButton = 66.0;

  /// Высота строки списка пород: миниатюра 54 плюс отступы.
  static const breedTile = 72.0;

  /// Эталон узкого экрана, на котором проверяется вёрстка.
  static const narrowScreenWidth = 320.0;
}
