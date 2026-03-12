import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../utils/translations.dart';
import '../pages/account_page.dart';
import '../pages/ads_page.dart';
import '../pages/cart_page.dart';
import '../pages/favorites_page.dart';
import '../pages/home_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);

    final pages = [
      HomePage(onTabChange: (i) => setState(() => index = i)),
      const AdsPage(),
      const FavoritesPage(),
      const CartPage(),
      const AccountPage(),
    ];

    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        onTap: (i) => setState(() => index = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), label: context.t.home),
          BottomNavigationBarItem(icon: const Icon(Icons.campaign_outlined), label: context.t.ads),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.favorite_border),
                if (app.favoritesCount > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: _Badge(app.favoritesCount),
                  ),
              ],
            ),
            label: context.t.favorites,
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (app.cartCount > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: _Badge(app.cartCount),
                  ),
              ],
            ),
            label: context.t.cart,
          ),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: context.t.account),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final int value;
  const _Badge(this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        value.toString(),
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

