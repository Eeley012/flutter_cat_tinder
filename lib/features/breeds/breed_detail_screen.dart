import 'package:flutter/material.dart';

import '../../data/models/breed.dart';
import '../../theme/tokens.dart';
import '../../widgets/breed_facts.dart';
import '../../widgets/cat_image.dart';

/// Детали породы: описание и характеристики (С7).
///
/// Порода приходит готовым объектом из каталога, поэтому запроса здесь нет.
class BreedDetailScreen extends StatelessWidget {
  const BreedDetailScreen({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final origin = breed.origin;
    final imageUrl = breed.imageUrl;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Порода'),
        titleTextStyle: theme.textTheme.titleMedium,
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        // Нижний отступ учитывает системную панель навигации: Android 15+
        // рисует содержимое под ней, и без этого последние строки текста
        // остаются нечитаемыми даже при прокрутке до упора.
        padding: EdgeInsets.only(
          bottom: AppSpacing.xxl + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl - 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(breed.name, style: theme.textTheme.headlineSmall),
                if (origin != null) ...[
                  const SizedBox(height: AppSpacing.sm - 1),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs + 2),
                      // Expanded, а не голый Text: на узком экране длинное название
                      // страны иначе выдавило бы строку за край.
                      Expanded(
                        child: Text(origin, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Картинка есть у 66 пород из 107, поэтому блок условный:
          // пустая рамка на её месте выглядела бы как сбой загрузки.
          if (imageUrl != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg + 2,
                AppSpacing.lg,
                0,
              ),
              child: CatPhoto(
                url: imageUrl,
                aspectRatio: breed.imageAspectRatio,
                maxHeight: 340,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl - 4,
              AppSpacing.xl,
              AppSpacing.xl - 4,
              0,
            ),
            child: BreedFacts(breed: breed),
          ),
        ],
      ),
    );
  }
}
