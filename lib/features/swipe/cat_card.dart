import 'package:flutter/material.dart';

import '../../data/models/breed.dart';
import '../../data/models/cat.dart';
import '../../theme/tokens.dart';
import '../../widgets/cat_image.dart';

/// Карточка текущего кота: фото во всю площадь, подпись с породой поверх него.
class CatCard extends StatelessWidget {
  const CatCard({required this.cat, required this.apiKeyMissing, super.key});

  final Cat cat;

  /// Если ключ не задан, API отдаёт котов вообще без породы. Подпись тогда
  /// говорит про ключ, а не про породу: иначе отсутствие ключа выглядит
  /// как испорченные данные (Р13).
  final bool apiKeyMissing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final breed = cat.breed;

    return Semantics(
      identifier: 'cat_card',
      image: true,
      label: breed == null
          ? 'Кот, порода не указана'
          : 'Кот породы ${breed.name}',
      child: DecoratedBox(
        key: const Key('cat_card'),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.14),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CatImage(url: cat.imageUrl),
              // Затемнение снизу: без него белая подпись теряется на светлом
              // фото. Это не украшение, а условие читаемости.
              const _BottomScrim(),
              Positioned(
                left: AppSpacing.xl - 4,
                right: AppSpacing.xl - 4,
                bottom: AppSpacing.xl - 4,
                child: _Caption(breed: breed, apiKeyMissing: apiKeyMissing),
              ),
              if (breed != null)
                const Positioned(
                  top: AppSpacing.md + 2,
                  right: AppSpacing.md + 2,
                  child: _DetailsHint(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomScrim extends StatelessWidget {
  const _BottomScrim();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        height: 190,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Color(0xC70E0C0A), Color(0x6B0E0C0A), Color(0x000E0C0A)],
              stops: [0, 0.42, 1],
            ),
          ),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.breed, required this.apiKeyMissing});

  final Breed? breed;
  final bool apiKeyMissing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Порода',
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.82),
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 1),
        _BreedName(breed: breed, apiKeyMissing: apiKeyMissing),
      ],
    );
  }
}

class _BreedName extends StatelessWidget {
  const _BreedName({required this.breed, required this.apiKeyMissing});

  final Breed? breed;
  final bool apiKeyMissing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = breed?.name;

    if (name != null) {
      return Semantics(
        identifier: 'cat_breed_name',
        child: Text(
          name,
          key: const Key('cat_breed_name'),
          // Длинные названия вроде Norwegian Forest Cat переносятся,
          // а не обрезаются — требование узкого экрана из С8.
          maxLines: 2,
          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
        ),
      );
    }

    final text = apiKeyMissing ? 'Ключ API не задан' : 'Не указана';
    return Semantics(
      identifier: 'cat_breed_name',
      child: Row(
        key: const Key('cat_breed_name'),
        children: [
          Icon(
            apiKeyMissing ? Icons.key_off_rounded : Icons.info_outline_rounded,
            size: 19,
            color: Colors.white.withValues(alpha: 0.8),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsHint extends StatelessWidget {
  const _DetailsHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x8C0E0C0A),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md - 1,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 13, color: Colors.white),
            const SizedBox(width: AppSpacing.xs + 1),
            Text(
              'Подробнее',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
