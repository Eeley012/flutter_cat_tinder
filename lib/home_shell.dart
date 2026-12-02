import 'package:flutter/material.dart';

import 'features/breeds/breeds_screen.dart';
import 'features/swipe/swipe_screen.dart';

/// Две вкладки приложения.
///
/// Экраны лежат в [IndexedStack], а не пересоздаются: прокрутка каталога и
/// позиция в списке сохраняются при переключении. Само состояние данных
/// при этом живёт ещё выше — в контроллерах над навигацией (Р1).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Снизу отступ не нужен: его добавляет сама панель вкладок.
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: const [SwipeScreen(), BreedsScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        // Список не const: Semantics не является const-конструктором.
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.crop_portrait_rounded),
            label: 'Коты',
          ),
          NavigationDestination(
            // Метка вкладки пород ставится на иконку: обернуть саму
            // NavigationDestination нельзя, панель обрабатывает её особо.
            icon: Semantics(
              identifier: 'breeds_tab',
              child: const Icon(Icons.list_rounded, key: Key('breeds_tab')),
            ),
            label: 'Породы',
          ),
        ],
      ),
    );
  }
}
