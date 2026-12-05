import 'package:flutter/material.dart';

import 'features/breeds/breeds_screen.dart';
import 'features/swipe/swipe_screen.dart';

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
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: const [SwipeScreen(), BreedsScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.crop_portrait_rounded),
            label: 'Коты',
          ),
          NavigationDestination(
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
