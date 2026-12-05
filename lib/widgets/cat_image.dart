import 'package:flutter/material.dart';

import '../theme/tokens.dart';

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
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ImagePlaceholder();
      },
      errorBuilder: (context, error, stackTrace) =>
          const _ImagePlaceholder(failed: true),
    );
  }
}

/// Кадр в пропорциях самого снимка, поэтому [BoxFit.cover] ничего не
/// обрезает; по высоте ограничен [maxHeight].
class CatPhoto extends StatelessWidget {
  const CatPhoto({
    required this.url,
    required this.aspectRatio,
    required this.maxHeight,
    super.key,
  });

  final String url;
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
