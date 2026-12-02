import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Единственный виджет, через который в приложении рисуются картинки из сети.
///
/// Решение Р4: обычный [Image.network] вместо `cached_network_image`. Кэша
/// в памяти, который Flutter держит сам, здесь достаточно — коты случайные,
/// и один и тот же адрес почти никогда не запрашивается дважды. Пакет при
/// этом приносил шестьдесят транзитивных зависимостей, включая SQLite.
///
/// Всё в одном месте ещё и потому, что обработка «картинка не загрузилась»
/// (состояние О8) должна выглядеть одинаково на всех экранах.
class CatImage extends StatelessWidget {
  const CatImage({required this.url, this.fit = BoxFit.cover, super.key});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      // Нужно только для разработки в браузере. CDN, на котором лежат фото
      // котов, не отдаёт заголовок Access-Control-Allow-Origin, а рендерер
      // CanvasKit читает пиксели через fetch — браузер такое чтение
      // запрещает, и картинка не рисуется совсем. Этот режим при неудаче
      // fetch отрисовывает фото обычным элементом <img>, которому
      // same-origin policy не мешает. На Android параметр не влияет ни на
      // что: там CORS не существует. Удаляется вместе с web/ (см. Р14).
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      // Плавное появление убирает рывок при подстановке уже закэшированного
      // кадра и заметно смягчает переход между котами.
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ImagePlaceholder();
      },
      // О8: адрес может быть битым, файл — удалённым, сеть — пропасть
      // посреди загрузки. Экран при этом остаётся рабочим.
      errorBuilder: (context, error, stackTrace) =>
          const _ImagePlaceholder(failed: true),
    );
  }
}

/// Фотография в кадре её собственной формы.
///
/// Раньше блок под фото был «вся ширина × фиксированная высота». От этого
/// при расширении окна блок становился всё более вытянутым, и [BoxFit.cover]
/// срезал верх и низ — вертикальный кот превращался в зазумленный поперечный
/// лоскут. Заметно это было уже на ширине телефона: 390 × 196 — почти 2:1,
/// тогда как коты обычно 4:3 или 3:4.
///
/// Теперь кадр принимает пропорции самого снимка, которые API сообщает
/// вместе с адресом. Поскольку форма кадра и форма фото совпадают,
/// обрезать нечего в принципе. Высота ограничена [maxHeight]: если по ширине
/// кадр оказался бы выше предела, он уменьшается целиком, сохраняя форму,
/// и центрируется. Ровно то поведение, которого ждут от просмотра фото.
class CatPhoto extends StatelessWidget {
  const CatPhoto({
    required this.url,
    required this.aspectRatio,
    required this.maxHeight,
    super.key,
  });

  final String url;

  /// Отношение ширины к высоте. `null`, если API размеров не сообщил, —
  /// тогда берётся умеренно альбомная форма, а не вытянутая полоса.
  final double? aspectRatio;

  final double maxHeight;

  static const _fallbackAspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: AspectRatio(
          // AspectRatio сам выбирает: уместиться по ширине или, если так
          // выходит слишком высоко, по высоте. Center ставит результат
          // посередине.
          aspectRatio: aspectRatio ?? _fallbackAspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: palette.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: CatImage(url: url),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({this.failed = false});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return ColoredBox(
      color: palette.chip,
      child: failed
          ? Center(
              child: Icon(
                Icons.image_not_supported_outlined,
                size: 36,
                color: palette.skip,
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
