// 4. Үндсэн дэлгэц: доод цэс (NavigationBar) + 5 таб

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: app.tabIndex,
            children: const [
              HomeScreen(),
              SearchScreen(),
              FavoritesScreen(),
              CartScreen(),
              ProfileScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: app.tabIndex,
            onDestinationSelected: app.setTab,
            backgroundColor: Colors.white,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Нүүр',
              ),
              const NavigationDestination(
                icon: Icon(Icons.search),
                label: 'Хайх',
              ),
              const NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Таалагдсан',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: app.cartCount > 0,
                  label: Text('${app.cartCount}'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: app.cartCount > 0,
                  label: Text('${app.cartCount}'),
                  child: const Icon(Icons.shopping_bag),
                ),
                label: 'Сагс',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Профайл',
              ),
            ],
          ),
        );
      },
    );
  }
}
