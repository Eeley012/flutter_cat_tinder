import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Прямоугольник-заглушка на месте будущего содержимого.
///
/// Скелетон, а не спиннер в пустоте: он показывает, где что появится, и
/// экран не прыгает, когда данные приходят. Пульсация даёт понять, что
/// загрузка идёт, не отвлекая от самого экрана.
class Skeleton extends StatefulWidget {
  const Skeleton({
    this.width,
    this.height,
    this.radius = AppRadius.tile,
    super.key,
  });

  /// Заглушка карточки кота: занимает всё доступное место.
  const Skeleton.card({super.key})
    : width = double.infinity,
      height = double.infinity,
      radius = AppRadius.card;

  final double? width;
  final double? height;
  final double radius;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return FadeTransition(
      opacity: Tween<double>(
        begin: 0.55,
        end: 1,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: palette.chip,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}
