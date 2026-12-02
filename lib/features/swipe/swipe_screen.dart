import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/cat.dart';
import '../../theme/tokens.dart';
import '../../widgets/error_view.dart';
import '../cat_detail/cat_detail_screen.dart';
import 'swipe_controller.dart';
import 'swipe_deck.dart';

/// Главный экран: случайный кот, счётчик лайков, лайк и пропуск.
class SwipeScreen extends StatelessWidget {
  const SwipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SwipeController>();
    final failure = controller.failure;

    return Column(
      children: [
        _TopBar(likes: controller.likes),
        Expanded(
          // Ошибка занимает место карточки, но строка со счётчиком остаётся
          // на экране: счётчик не теряется при сбое — О2.
          child: failure != null && controller.cat == null
              ? ErrorView(failure: failure, onRetry: controller.load)
              : SwipeDeck(
                  controller: controller,
                  onOpenDetails: (cat) => _openDetails(context, cat),
                ),
        ),
      ],
    );
  }

  void _openDetails(BuildContext context, Cat cat) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => CatDetailScreen(cat: cat)));
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.likes});

  final int likes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.sm,
        bottom: AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text('Кототиндер', style: theme.textTheme.titleLarge),
          ),
          _LikeCounter(likes: likes),
        ],
      ),
    );
  }
}

/// Счётчик лайков. Число меняется с короткой анимацией — иначе прирост
/// легко не заметить, и действие кажется не сработавшим.
class _LikeCounter extends StatelessWidget {
  const _LikeCounter({required this.likes});

  final int likes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return Semantics(
      identifier: 'like_counter',
      // Метка читается вслух как «Лайков: 12» — число есть и в тексте.
      label: 'Лайков: $likes',
      child: Container(
        key: const Key('like_counter'),
        decoration: BoxDecoration(
          color: palette.card,
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        padding: const EdgeInsets.only(
          left: AppSpacing.md - 1,
          right: AppSpacing.lg - 2,
          top: AppSpacing.sm - 1,
          bottom: AppSpacing.sm - 1,
        ),
        child: Row(
          children: [
            Icon(
              Icons.favorite_rounded,
              size: 16,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: AppSpacing.sm - 1),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: Tween<double>(begin: 0.7, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Text(
                '$likes',
                // Ключ по значению: без него AnimatedSwitcher считает текст
                // тем же виджетом и анимации не будет.
                key: ValueKey<int>(likes),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
