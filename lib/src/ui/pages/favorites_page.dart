import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../utils/translations.dart';
import '../widgets/product_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final favorites = app.products.where(app.isFavorite).toList();

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.t.favoritesTitle),
          centerTitle: false,
        ),
        body: favorites.isEmpty
            ? Center(child: Text(context.t.noFavorites))
            : GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: favorites.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: .72,
                ),
                itemBuilder: (context, index) {
                  final product = favorites[index];
                  return ProductCard(product: product);
                },
              ),
      ),
    );
  }
}

