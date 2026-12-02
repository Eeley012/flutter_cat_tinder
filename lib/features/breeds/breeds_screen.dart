import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/breed.dart';
import '../../theme/tokens.dart';
import '../../widgets/cat_image.dart';
import '../../widgets/error_view.dart';
import '../../widgets/skeleton.dart';
import 'breed_detail_screen.dart';
import 'breeds_controller.dart';

/// Каталог пород (С6).
class BreedsScreen extends StatefulWidget {
  const BreedsScreen({super.key});

  @override
  State<BreedsScreen> createState() => _BreedsScreenState();
}

class _BreedsScreenState extends State<BreedsScreen> {
  @override
  void initState() {
    super.initState();
    // loadOnce сам ничего не делает, если каталог уже загружен, поэтому
    // переключение вкладок его не перезагружает — требование С6.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BreedsController>().loadOnce();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BreedsController>();
    final breeds = controller.breeds;
    final failure = controller.failure;

    final Widget body;
    if (breeds.isEmpty && failure != null) {
      // Сбой на первой загрузке: показывать нечего, кроме него.
      body = ErrorView(failure: failure, onRetry: controller.retry);
    } else if (breeds.isEmpty && controller.isLoading) {
      body = const _ListSkeleton();
    } else if (breeds.isEmpty) {
      body = _Empty(onRetry: controller.retry);
    } else {
      // Список уже загружен: сбой повторной загрузки его не стирает,
      // и каталог остаётся читаемым — О2 и С6.
      body = _BreedList(breeds: breeds);
    }

    return Column(
      children: [
        _Header(count: breeds.length),
        Expanded(child: body),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xl - 4,
        right: AppSpacing.xl - 4,
        top: AppSpacing.md - 2,
        bottom: AppSpacing.md + 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text('Породы', style: theme.textTheme.headlineMedium),
          ),
          if (count > 0) Text('$count всего', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _BreedList extends StatelessWidget {
  const _BreedList({required this.breeds});

  final List<Breed> breeds;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: breeds.length,
      itemBuilder: (context, index) => _BreedTile(breed: breeds[index]),
    );
  }
}

class _BreedTile extends StatelessWidget {
  const _BreedTile({required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final origin = breed.origin;
    final imageUrl = breed.imageUrl;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.tile),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BreedDetailScreen(breed: breed),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm + 1,
        ),
        child: Row(
          children: [
            _Thumb(imageUrl: imageUrl, name: breed.name),
            const SizedBox(width: AppSpacing.md + 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(breed.name, style: theme.textTheme.titleMedium),
                  if (origin != null) ...[
                    const SizedBox(height: 2),
                    Text(origin, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: AppPalette.of(context).skip,
            ),
          ],
        ),
      ),
    );
  }
}

/// Миниатюра породы. У 41 породы из 107 картинки нет — вместо неё
/// показывается первая буква названия, а не пустая серая плитка.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.imageUrl, required this.name});

  final String? imageUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final url = imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tile - 2),
      child: SizedBox(
        width: 54,
        height: 54,
        child: url != null
            ? CatImage(url: url)
            : ColoredBox(
                color: palette.chip,
                child: Center(
                  child: Text(
                    name.substring(0, 1).toUpperCase(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      itemCount: 8,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.md + 2),
        child: Row(
          children: [
            Skeleton(width: 54, height: 54),
            SizedBox(width: AppSpacing.md + 1),
            Expanded(child: Skeleton(height: 16)),
          ],
        ),
      ),
    );
  }
}

/// Источник ответил, но не знает ни одной породы.
///
/// Это не сбой, поэтому текст нейтральный. Но кнопка повтора нужна: без неё
/// человек остаётся на экране, с которого нечего сделать.
class _Empty extends StatelessWidget {
  const _Empty({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pets_outlined,
              size: 36,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Породы не найдены',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}
