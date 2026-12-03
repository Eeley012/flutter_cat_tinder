import 'package:flutter/material.dart';

import '../../data/models/cat.dart';
import '../../theme/tokens.dart';
import '../../widgets/breed_facts.dart';
import '../../widgets/cat_image.dart';

/// Детали кота: то же изображение и вся информация о породе, которую отдаёт
/// источник (С5).
///
/// Кот передаётся готовым объектом, повторный запрос не делается. Поэтому
/// экран не может показать другого кота, и у него нет ни загрузки, ни ошибки.
class CatDetailScreen extends StatelessWidget {
  const CatDetailScreen({required this.cat, super.key});

  final Cat cat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final breed = cat.breed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали кота'),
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
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CatPhoto(
              url: cat.imageUrl,
              aspectRatio: cat.imageAspectRatio,
              maxHeight: 380,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl - 4,
              AppSpacing.lg + 2,
              AppSpacing.xl - 4,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Порода',
                  style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
                ),
                const SizedBox(height: AppSpacing.xs + 1),
                Text(
                  breed?.name ?? 'Не указана',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.lg + 2),
                if (breed != null)
                  BreedFacts(breed: breed)
                else
                  Text(
                    'Источник не сообщил породу этого кота, поэтому '
                    'характеристик нет.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
