import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/cat.dart';
import '../../theme/tokens.dart';
import '../../widgets/skeleton.dart';
import 'cat_card.dart';
import 'swipe_controller.dart';

class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    required this.controller,
    required this.onOpenDetails,
    super.key,
  });

  final SwipeController controller;
  final void Function(Cat cat) onOpenDetails;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

class _SwipeDeckState extends State<SwipeDeck>
    with SingleTickerProviderStateMixin {
  Offset _drag = Offset.zero;

  Cat? _flying;
  Offset _flyFrom = Offset.zero;
  bool _flyingRight = false;

  Offset? _snapFrom;

  late final AnimationController _fly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  static const _thresholdFraction = 0.28;
  static const _velocityThreshold = 700.0;
  static const _maxCardWidth = 420.0;

  @override
  void initState() {
    super.initState();
    _snap.addListener(_onSnapTick);
  }

  @override
  void dispose() {
    _snap.removeListener(_onSnapTick);
    _fly.dispose();
    _snap.dispose();
    super.dispose();
  }

  double get _cardWidth =>
      MediaQuery.sizeOf(context).width.clamp(0.0, _maxCardWidth);

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.controller.isActing) return;
    setState(() => _drag += details.delta);
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dx;
    final passed = _drag.dx.abs() > _cardWidth * _thresholdFraction;
    final flung = velocity.abs() > _velocityThreshold;
    if (passed || flung) {
      _fling(right: (passed ? _drag.dx : velocity) > 0);
    } else {
      _snapBack();
    }
  }

  Future<void> _fling({required bool right}) async {
    final cat = widget.controller.cat;
    // Вторая защита поверх контроллерной: без неё быстрые нажатия успевали
    // бы запустить вторую анимацию.
    if (cat == null || widget.controller.isActing || _flying != null) return;

    if (right) {
      unawaited(HapticFeedback.lightImpact());
    }

    setState(() {
      _snapFrom = null;
      _flying = cat;
      _flyFrom = _drag;
      _flyingRight = right;
      _drag = Offset.zero;
    });

    final action = right ? widget.controller.like() : widget.controller.skip();

    await Future.wait<void>([action, _fly.forward(from: 0)]);

    if (!mounted) return;
    setState(() => _flying = null);
  }

  Future<void> _snapBack() async {
    _snapFrom = _drag;
    await _snap.forward(from: 0);
    if (!mounted) return;
    setState(() {
      _drag = Offset.zero;
      _snapFrom = null;
    });
  }

  void _onSnapTick() {
    final from = _snapFrom;
    if (from == null) return;
    final t = Curves.easeOutBack.transform(_snap.value);
    setState(() => _drag = Offset(from.dx * (1 - t), from.dy * (1 - t)));
  }

  double _angleFor(double dx) => (dx / _cardWidth) * 0.28;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final cat = controller.cat;
    final flying = _flying;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxCardWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Stack(
                  children: [
                    const _BackingCard(),
                    if (cat != null)
                      _DraggableCard(
                        cat: cat,
                        offset: _drag,
                        angle: _angleFor(_drag.dx),
                        progress: (_drag.dx / (_cardWidth * _thresholdFraction))
                            .clamp(-1.0, 1.0),
                        apiKeyMissing: controller.isApiKeyMissing,
                        onTap: cat.hasBreed
                            ? () => widget.onOpenDetails(cat)
                            : null,
                        onDragUpdate: _onDragUpdate,
                        onDragEnd: _onDragEnd,
                      )
                    else
                      const Positioned.fill(child: Skeleton.card()),
                    if (flying != null) _buildFlying(flying),
                  ],
                ),
              ),
            ),
          ),
        ),
        _ActionButtons(
          enabled: cat != null && !controller.isActing,
          onSkip: () => _fling(right: false),
          onLike: () => _fling(right: true),
        ),
      ],
    );
  }

  Widget _buildFlying(Cat cat) {
    return AnimatedBuilder(
      animation: _fly,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_fly.value);
        final target = Offset(
          (_flyingRight ? 1 : -1) * _cardWidth * 1.6,
          _flyFrom.dy - 60,
        );
        final offset = Offset(
          _flyFrom.dx + (target.dx - _flyFrom.dx) * t,
          _flyFrom.dy + (target.dy - _flyFrom.dy) * t,
        );
        return Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 1 - t * 0.6,
              child: Transform.translate(
                offset: offset,
                child: Transform.rotate(
                  angle: _angleFor(offset.dx),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: CatCard(
        cat: cat,
        apiKeyMissing: widget.controller.isApiKeyMissing,
      ),
    );
  }
}

class _BackingCard extends StatelessWidget {
  const _BackingCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Positioned(
      left: AppSpacing.md,
      right: AppSpacing.md,
      top: AppSpacing.lg,
      bottom: -AppSpacing.sm,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.chip,
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    );
  }
}

class _DraggableCard extends StatelessWidget {
  const _DraggableCard({
    required this.cat,
    required this.offset,
    required this.angle,
    required this.progress,
    required this.apiKeyMissing,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final Cat cat;
  final Offset offset;
  final double angle;

  final double progress;

  final bool apiKeyMissing;
  final VoidCallback? onTap;
  final void Function(DragUpdateDetails) onDragUpdate;
  final void Function(DragEndDetails) onDragEnd;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: angle,
          child: GestureDetector(
            onTap: onTap,
            onHorizontalDragUpdate: onDragUpdate,
            onHorizontalDragEnd: onDragEnd,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CatCard(cat: cat, apiKeyMissing: apiKeyMissing),
                _DragHint(progress: progress),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DragHint extends StatelessWidget {
  const _DragHint({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final magnitude = progress.abs();
    if (magnitude < 0.08) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final liking = progress > 0;
    final opacity = magnitude;

    return IgnorePointer(
      child: Center(
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: liking
                  ? theme.colorScheme.primary
                  : const Color(0xB31E1C19),
              shape: BoxShape.circle,
            ),
            child: Icon(
              liking ? Icons.favorite_rounded : Icons.close_rounded,
              size: 46,
              color: liking ? theme.colorScheme.onPrimary : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.enabled,
    required this.onSkip,
    required this.onLike,
  });

  final bool enabled;
  final VoidCallback onSkip;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xl + 2,
        bottom: AppSpacing.md - 2,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(
            identifier: 'dislike_button',
            button: true,
            label: 'Пропустить',
            child: _RoundButton(
              key: const Key('dislike_button'),
              onPressed: enabled ? onSkip : null,
              background: palette.card,
              border: palette.border,
              icon: Icons.close_rounded,
              iconColor: palette.skip,
              iconSize: 25,
            ),
          ),
          const SizedBox(width: AppSpacing.xl + 6),
          Semantics(
            identifier: 'like_button',
            button: true,
            label: 'Лайк',
            child: _RoundButton(
              key: const Key('like_button'),
              onPressed: enabled ? onLike : null,
              background: theme.colorScheme.primary,
              icon: Icons.favorite_rounded,
              iconColor: theme.colorScheme.onPrimary,
              iconSize: 29,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.onPressed,
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    this.border,
    super.key,
  });

  final VoidCallback? onPressed;
  final Color background;
  final Color? border;
  final IconData icon;
  final Color iconColor;
  final double iconSize;

  BorderSide get _side {
    final color = border;
    return color == null
        ? BorderSide.none
        : BorderSide(color: color, width: 1.5);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: SizedBox(
        width: AppSizes.actionButton,
        height: AppSizes.actionButton,
        child: Material(
          color: background,
          shape: CircleBorder(side: _side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Center(
              child: Icon(icon, size: iconSize, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}
