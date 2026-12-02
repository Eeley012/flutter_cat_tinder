import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/cat_api_client.dart';
import 'features/breeds/breeds_controller.dart';
import 'features/swipe/swipe_controller.dart';
import 'home_shell.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(CatTinderApp(client: CatApiClient()));
}

class CatTinderApp extends StatelessWidget {
  const CatTinderApp({required this.client, super.key});

  final CatApiClient client;

  @override
  Widget build(BuildContext context) {
    // Провайдеры стоят ВЫШЕ MaterialApp, то есть выше Navigator и выше
    // панели вкладок. Это и есть решение Р1: переход в детали, возврат Back
    // и переключение вкладок не могут сбросить ни кота, ни счётчик, ни
    // загруженный каталог — состоянию просто некуда деться.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SwipeController>(
          create: (_) => SwipeController(client)..load(),
        ),
        ChangeNotifierProvider<BreedsController>(
          create: (_) => BreedsController(client),
        ),
      ],
      child: MaterialApp(
        title: 'Кототиндер',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        // themeMode не задаём: по умолчанию ThemeMode.system, то есть тема
        // следует системной — требование С8.
        home: const HomeShell(),
      ),
    );
  }
}
