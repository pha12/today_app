import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/language_state.dart';
import '../../utils/translations.dart';
import '../widgets/product_card.dart';
import '../widgets/today_logo.dart';

/// Page d'accueil — relation API produits :
/// Les produits affichés viennent de l'API
/// https://testetodayonligne.todayonlineshop.com/admin/api_products.php
/// (chargés via ApiConfig.productsUrl → ApiService.getProducts()).
class HomePage extends StatelessWidget {
  final ValueChanged<int>? onTabChange;
  const HomePage({super.key, this.onTabChange});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final products = app.filteredProducts;
    final categories = app.categories;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _HeaderBar(
              searchValue: app.search,
              onSearchChanged: app.setSearch,
              cartCount: app.cartCount,
              favoritesCount: app.favoritesCount,
              onTabChange: onTabChange,
            ),
          ),
          SliverToBoxAdapter(
            child: _OfferSlider(contentList: app.contentList),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _CategoryChip(
                          label: context.t.all,
                          selected: app.selectedCategoryId == null,
                          onTap: () => app.setCategory(null),
                        ),
                        ...categories.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: _CategoryChip(
                              label: c.name,
                              selected: app.selectedCategoryId == c.id,
                              onTap: () => app.setCategory(c.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.t.products,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            sliver: !app.productsAndCategoriesLoaded && products.isEmpty
                ? const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : products.isEmpty
                    ? const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('Aucun produit trouvé')),
                      )
                    : SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = products[index];
                        return ProductCard(product: product);
                      },
                      childCount: products.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: .72,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OfferSlider extends StatefulWidget {
  final List<ContentItem> contentList;

  const _OfferSlider({required this.contentList});

  @override
  State<_OfferSlider> createState() => _OfferSliderState();
}

class _OfferSliderState extends State<_OfferSlider> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  static const List<String> _fallbackImages = [
    'https://images.unsplash.com/photo-1607082348824-0a96f2a4b9da?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1607083206869-4c7672df7228?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1544117519-31a4b719223d?auto=format&fit=crop&w=1200&q=80',
  ];

  int get _itemCount => widget.contentList.isNotEmpty ? widget.contentList.length : _fallbackImages.length;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _autoScroll();
    });
  }

  void _autoScroll() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      _currentIndex = (_currentIndex + 1) % _itemCount;
      if (_controller.hasClients) {
        _controller.animateToPage(_currentIndex, duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      }
      _autoScroll();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fromContent = widget.contentList.isNotEmpty;
    return Column(
      children: [
        Container(
          height: 180,
          margin: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) => setState(() => _currentIndex = index),
                  itemCount: _itemCount,
                  itemBuilder: (context, index) {
                    if (fromContent) {
                      final item = widget.contentList[index];
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: CircularProgressIndicator());
                            },
                            errorBuilder: (context, error, stackTrace) => _placeholder(),
                          ),
                          if (item.title.isNotEmpty)
                            Positioned(
                              bottom: 20,
                              left: 20,
                              child: Text(
                                item.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  shadows: [Shadow(color: Colors.black, blurRadius: 4)],
                                ),
                              ),
                            ),
                        ],
                      );
                    }
                    return Image.network(
                      _fallbackImages[index],
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) => _placeholder(),
                    );
                  },
                ),
                Positioned(
                  bottom: 20,
                  left: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      context.t.promoOfDay,
                      style: const TextStyle(
                        color: Color(0xFF8B0000),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 20,
                  child: Row(
                    children: List.generate(
                      _itemCount,
                      (index) => Container(
                        margin: const EdgeInsets.only(left: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentIndex == index ? Colors.white : Colors.white54,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _placeholder() => Container(
        color: Colors.grey[300],
        child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
      );
}

class _HeaderBar extends StatefulWidget {
  final String searchValue;
  final ValueChanged<String> onSearchChanged;
  final int cartCount;
  final int favoritesCount;
  final ValueChanged<int>? onTabChange;

  const _HeaderBar({
    required this.searchValue,
    required this.onSearchChanged,
    required this.cartCount,
    required this.favoritesCount,
    this.onTabChange,
  });

  @override
  State<_HeaderBar> createState() => _HeaderBarState();
}

class _HeaderBarState extends State<_HeaderBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchValue);
  }

  @override
  void didUpdateWidget(_HeaderBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchValue != oldWidget.searchValue) {
      _searchController.text = widget.searchValue;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF8B0000), // Rouge foncé (maroon)
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Logo dans un carré blanc à gauche
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
            padding: const EdgeInsets.all(6),
            child: const TodayLogo(size: 24, showSubtitle: false),
          ),
          const SizedBox(width: 12),
          // Barre de recherche au centre
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: widget.onSearchChanged,
                decoration: InputDecoration(
                  hintText: context.t.search,
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            widget.onSearchChanged('');
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Bouton de recherche
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white, size: 20),
              onPressed: () {},
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 8),
          // Icône favoris
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.white, size: 24),
                onPressed: () => widget.onTabChange?.call(2), // Index Favoris
              ),
              if (widget.favoritesCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        widget.favoritesCount.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Séparateur vertical
          Container(width: 1, height: 24, color: Colors.white.withOpacity(0.3)),
          const SizedBox(width: 4),
          // Bouton langue FR/EN
          Builder(
            builder: (context) {
              try {
                final lang = LanguageScope.of(context);
                return IconButton(
                  icon: Text(
                    lang.isFrench ? 'FR' : 'EN',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () => lang.toggleLanguage(),
                  tooltip: lang.isFrench ? 'Switch to English' : 'Passer en français',
                );
              } catch (_) {
                return const SizedBox.shrink();
              }
            },
          ),
          // Icône compte
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white, size: 24),
            onPressed: () => widget.onTabChange?.call(4), // Index Compte
          ),
          // Icône panier avec badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 24),
                onPressed: () => widget.onTabChange?.call(3), // Index Panier
              ),
              if (widget.cartCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        widget.cartCount.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF4CAF50) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFF4CAF50) : const Color(0xFF4CAF50),
            width: selected ? 2.5 : 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF4CAF50).withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  )
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 18,
              ),
            if (selected) const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF4CAF50),
                fontWeight: selected ? FontWeight.bold : FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

