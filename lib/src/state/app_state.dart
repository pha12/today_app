import 'package:flutter/material.dart';

import '../data/api_service.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import 'profile_storage.dart';

class AppState extends ChangeNotifier {
  /// Produits chargés uniquement depuis l'API api_products.php (pas de mock).
  List<Product> _products = [];
  List<Category> _categories = MockData.categories;
  List<ContentItem> _contentList = [];
  bool _productsAndCategoriesLoaded = false;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  List<ContentItem> get contentList => _contentList;
  bool get productsAndCategoriesLoaded => _productsAndCategoriesLoaded;

  final Set<int> _favoriteIds = {};
  final Map<int, int> _cartQty = {};
  String _search = '';
  int? _selectedCategoryId;
  UserProfile? _profile;

  String get search => _search;
  int? get selectedCategoryId => _selectedCategoryId;
  UserProfile? get profile => _profile;

  int get favoritesCount => _favoriteIds.length;
  int get cartCount => _cartQty.values.fold(0, (a, b) => a + b);

  List<CartLine> get cartLines => _cartQty.entries
      .where((e) => _products.any((p) => p.id == e.key))
      .map((e) {
        final product = _products.firstWhere((p) => p.id == e.key);
        return CartLine(product: product, qty: e.value);
      }).toList();

  int get cartTotalFr => cartLines.fold(0, (a, line) => a + line.product.priceFr * line.qty);

  List<Product> get filteredProducts {
    final q = _search.trim().toLowerCase();
    return products.where((p) {
      final matchesQuery = q.isEmpty || p.name.toLowerCase().contains(q) || p.description.toLowerCase().contains(q);
      final matchesCategory = _selectedCategoryId == null || p.categoryId == _selectedCategoryId;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  bool isFavorite(Product p) => _favoriteIds.contains(p.id);

  int quantityInCart(Product p) => _cartQty[p.id] ?? 0;

  void toggleFavorite(Product p) {
    if (_favoriteIds.contains(p.id)) {
      _favoriteIds.remove(p.id);
    } else {
      _favoriteIds.add(p.id);
    }
    notifyListeners();
  }

  void addToCart(Product p) {
    _cartQty[p.id] = (_cartQty[p.id] ?? 0) + 1;
    notifyListeners();
  }

  void updateQty(Product p, int qty) {
    if (qty <= 0) {
      _cartQty.remove(p.id);
    } else {
      _cartQty[p.id] = qty;
    }
    notifyListeners();
  }

  void removeFromCart(Product p) {
    _cartQty.remove(p.id);
    notifyListeners();
  }

  void clearCart() {
    _cartQty.clear();
    notifyListeners();
  }

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  Future<void> loadProfile() async {
    _profile = await ProfileStorage.load();
    notifyListeners();
  }

  /// Charge les produits depuis l'API api_products.php uniquement (home + liste produits).
  /// Catégories et content depuis leurs APIs respectives.
  Future<void> loadProductsAndCategoriesFromApi() async {
    final apiCategories = await ApiService.getCategories();
    final apiProducts = await ApiService.getProducts();
    final apiContent = await ApiService.getContent();
    _products = apiProducts;
    if (apiCategories.isNotEmpty) _categories = apiCategories;
    _contentList = apiContent;
    _productsAndCategoriesLoaded = true;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile p) async {
    _profile = p;
    await ProfileStorage.save(p);
    notifyListeners();
  }

  Future<void> clearProfile() async {
    _profile = null;
    await ProfileStorage.clear();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState notifier,
    required Widget child,
  }) : super(notifier: notifier, child: child);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in context');
    return scope!.notifier!;
  }
}

