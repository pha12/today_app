import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/models.dart';

class ApiService {
  static final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static String _fullImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = ApiConfig.imageBaseUrl.trim();
    if (base.isEmpty) return path;
    final sep = base.endsWith('/') ? '' : '/';
    return '$base$sep${path.startsWith('/') ? path.substring(1) : path}';
  }

  /// URL complète pour les images produits (API PHP api_products.php).
  static String _fullProductImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = ApiConfig.productsImageBaseUrl.trim();
    if (base.isEmpty) return path;
    final sep = base.endsWith('/') ? '' : '/';
    return '$base$sep${path.startsWith('/') ? path.substring(1) : path}';
  }

  /// Récupère les catégories depuis la base de données.
  static Future<List<Category>> getCategories() async {
    try {
      final res = await _dio.get(ApiConfig.categoriesUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return Category(
          id: (m['id'] is int)
              ? m['id'] as int
              : int.tryParse(m['id'].toString()) ?? 0,
          name: (m['name'] as String?) ?? '',
          slug: (m['slug'] as String?) ?? '',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Récupère les produits depuis l'API PHP api_products.php (success, data[]).
  /// Champs API : id, name, price, image, description, category_id, sale_price, offer_price, is_offer, population.
  static Future<List<Product>> getProducts({int? categoryId}) async {
    try {
      var url = ApiConfig.productsUrl;
      if (categoryId != null && categoryId > 0) {
        url += '?category_id=$categoryId';
      }
      final res = await _dio.get(url);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        final img = (m['image'] as String?)?.trim() ?? '';
        final price = (m['price'] is int)
            ? m['price'] as int
            : int.tryParse(m['price']?.toString() ?? '0') ?? 0;
        final saleP = (m['sale_price'] is int)
            ? m['sale_price'] as int
            : int.tryParse(m['sale_price']?.toString() ?? '0') ?? 0;
        final offerP = m['offer_price'] != null
            ? ((m['offer_price'] is int)
                ? m['offer_price'] as int
                : int.tryParse(m['offer_price'].toString()))
            : null;
        final isOff = (m['is_offer'] == 1) || (m['is_offer'] == true);
        final priceFr = isOff && offerP != null
            ? offerP
            : (saleP > 0 ? saleP : price);
        return Product(
          id: (m['id'] is int)
              ? m['id'] as int
              : int.tryParse(m['id'].toString()) ?? 0,
          name: (m['name'] as String?) ?? '',
          priceFr: priceFr,
          salePrice: saleP,
          offerPrice: offerP,
          isOffer: isOff,
          imageUrl: _fullProductImageUrl(img),
          description: (m['description'] as String?) ?? '',
          categoryId: m['category_id'] != null
              ? (m['category_id'] is int
                  ? m['category_id'] as int
                  : int.tryParse(m['category_id'].toString()))
              : null,
          population: m['population']?.toString(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Contenu actif pour Promo du jour (table content, is_active = 1). Relation : home → content.
  static Future<List<ContentItem>> getContent() async {
    try {
      final res = await _dio.get(ApiConfig.contentUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        final img = (m['image'] as String?) ?? '';
        return ContentItem(
          id: (m['id'] is int)
              ? m['id'] as int
              : int.tryParse(m['id'].toString()) ?? 0,
          title: (m['title'] as String?) ?? '',
          imageUrl: _fullImageUrl(img),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Connexion : téléphone + mot de passe. Retourne le profil ou null.
  static Future<UserProfile?> login({
    required String telephone,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.authUrl,
        data: {'action': 'login', 'telephone': telephone, 'password': password},
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      final p = json['profile'] as Map<String, dynamic>?;
      if (p == null) return null;
      final id = p['id'] != null
          ? (p['id'] is int ? p['id'] as int : int.tryParse(p['id'].toString()))
          : null;
      return UserProfile(
        id: id,
        nom: (p['nom'] as String?) ?? '',
        age: (p['age'] is int)
            ? p['age'] as int
            : int.tryParse(p['age'].toString()) ?? 0,
        telephone: (p['telephone'] as String?) ?? '',
        mail: (p['mail'] as String?) ?? '',
        adresseDomicile: (p['adresseDomicile'] as String?) ?? '',
        localisation: (p['localisation'] as String?) ?? '',
        password: password,
      );
    } catch (_) {
      return null;
    }
  }

  /// Inscription : enregistre le profil en base et retourne le profil ou null.
  static Future<UserProfile?> register({
    required String nom,
    required int age,
    required String telephone,
    required String mail,
    required String adresseDomicile,
    required String localisation,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.authUrl,
        data: {
          'action': 'register',
          'nom': nom,
          'age': age,
          'telephone': telephone,
          'mail': mail,
          'adresseDomicile': adresseDomicile,
          'localisation': localisation,
          'password': password,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      final p = json['profile'] as Map<String, dynamic>?;
      if (p == null) return null;
      final id = p['id'] != null
          ? (p['id'] is int ? p['id'] as int : int.tryParse(p['id'].toString()))
          : null;
      return UserProfile(
        id: id,
        nom: (p['nom'] as String?) ?? nom,
        age: (p['age'] is int) ? p['age'] as int : age,
        telephone: (p['telephone'] as String?) ?? telephone,
        mail: (p['mail'] as String?) ?? mail,
        adresseDomicile: (p['adresseDomicile'] as String?) ?? adresseDomicile,
        localisation: (p['localisation'] as String?) ?? localisation,
        password: password,
      );
    } catch (_) {
      return null;
    }
  }

  /// Crée une commande en base (tables orders + order_items). Retourne order_id ou null.
  static Future<int?> createOrder({
    required int? clientId,
    required String? clientTelephone,
    required int totalAmount,
    required List<CartLine> lines,
    String? paymentMethod,
  }) async {
    try {
      final body = {
        'client_id': clientId,
        'client_telephone': clientTelephone,
        'total': totalAmount,
        'payment_method': paymentMethod ?? 'mobile',
        'items': lines
            .map(
              (e) => {
                'product_id': e.product.id,
                'quantity': e.qty,
                'unit_price': e.product.priceFr,
              },
            )
            .toList(),
      };
      final res = await _dio.post(ApiConfig.ordersUrl, data: body);
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      final id = json['order_id'];
      return id is int ? id : (id != null ? int.tryParse(id.toString()) : null);
    } catch (_) {
      return null;
    }
  }

  /// Enregistre le paiement en base (tables payments, payment_items). Relation : payment_page → payments.
  static Future<bool> recordPayment({
    required int orderId,
    required int? clientId,
    required int amount,
    required String method,
    required List<CartLine> lines,
    String status = 'completed',
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.paymentsUrl,
        data: {
          'order_id': orderId,
          'client_id': clientId,
          'amount': amount,
          'method': method,
          'status': status,
          'items': lines
              .map(
                (e) => {
                  'product_id': e.product.id,
                  'quantity': e.qty,
                  'amount': e.product.priceFr * e.qty,
                },
              )
              .toList(),
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }

  /// Contact : envoi message (table contact_messages).
  static Future<bool> sendContact({
    required String message,
    String name = '',
    String email = '',
    String phone = '',
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.contactUrl,
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'message': message,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }

  /// Bannières (table public_banners). Retourne liste de { id, title, image, link, position }.
  static Future<List<Map<String, dynamic>>> getBanners() async {
    try {
      final res = await _dio.get(ApiConfig.bannersUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Offres (table offers).
  static Future<List<Map<String, dynamic>>> getOffers() async {
    try {
      final res = await _dio.get(ApiConfig.offersUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Marques (table brands).
  static Future<List<Map<String, dynamic>>> getBrands() async {
    try {
      final res = await _dio.get(ApiConfig.brandsUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Paramètres app (table settings). Retourne Map clé → valeur.
  static Future<Map<String, String>> getSettings() async {
    try {
      final res = await _dio.get(ApiConfig.settingsUrl);
      if (res.statusCode != 200) return {};
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return {};
      final data = json['data'];
      if (data is Map)
        return data.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''));
      return {};
    } catch (_) {
      return {};
    }
  }

  /// À propos (table about). Retourne un seul enregistrement.
  static Future<Map<String, dynamic>> getAbout() async {
    try {
      final res = await _dio.get(ApiConfig.aboutUrl);
      if (res.statusCode != 200) return {};
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return {};
      final data = json['data'];
      if (data is Map) return Map<String, dynamic>.from(data);
      return {};
    } catch (_) {
      return {};
    }
  }

  /// Produits populaires (table popular ou products).
  static Future<List<Product>> getPopular() async {
    try {
      final res = await _dio.get(ApiConfig.popularUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        final img = (m['image_url'] as String?) ?? '';
        final pf = (m['price_fr'] is int)
            ? m['price_fr'] as int
            : int.tryParse(m['price_fr']?.toString() ?? '0') ?? 0;
        final saleP = (m['sale_price'] is int) ? m['sale_price'] as int : pf;
        final offerP = m['offer_price'] != null
            ? ((m['offer_price'] is int)
                  ? m['offer_price'] as int
                  : int.tryParse(m['offer_price'].toString()))
            : null;
        final isOff = (m['is_offer'] == 1) || (m['is_offer'] == true);
        return Product(
          id: (m['id'] is int)
              ? m['id'] as int
              : int.tryParse(m['id'].toString()) ?? 0,
          name: (m['name'] as String?) ?? '',
          priceFr: pf,
          salePrice: saleP,
          offerPrice: offerP,
          isOffer: isOff,
          imageUrl: _fullImageUrl(img),
          description: (m['description'] as String?) ?? '',
          categoryId: m['category_id'] != null
              ? (m['category_id'] is int
                    ? m['category_id'] as int
                    : int.tryParse(m['category_id'].toString()))
              : null,
          population: m['population']?.toString(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Produits : ajout en base (table products). Relation home / admin → products.
  static Future<bool> createProduct({
    required String name,
    required int priceFr,
    required String description,
    String imageUrl = '',
    int? categoryId,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.productsUrl,
        data: {
          'action': 'create',
          'name': name,
          'price_fr': priceFr,
          'description': description,
          'image_url': imageUrl,
          'category_id': categoryId,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }

  /// Publicité média : publication (insertion directe en base, table publicite_media).
  static Future<int?> publishPubliciteMedia({
    required int clientId,
    required String mediaUrl,
    String mediaType = 'image',
    String thumbnailUrl = '',
    String description = '',
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.publiciteMediaUrl,
        data: {
          'client_id': clientId,
          'media_type': mediaType,
          'media_url': mediaUrl,
          'thumbnail_url': thumbnailUrl,
          'description': description,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      final id = json['id'];
      return id is int ? id : (id != null ? int.tryParse(id.toString()) : null);
    } catch (_) {
      return null;
    }
  }

  /// Upload fichier pour publicité (multipart) → retourne media_url ou null.
  static Future<String?> uploadPubliciteFile({
    required String filePath,
    required int clientId,
  }) async {
    try {
      final formData = FormData.fromMap({
        'client_id': clientId.toString(),
        'file': await MultipartFile.fromFile(
          filePath,
          filename: filePath.split(Platform.pathSeparator).last,
        ),
      });
      final res = await _dio.post(
        ApiConfig.publiciteUploadUrl,
        data: formData,
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      final url = json['media_url'] as String?;
      return url?.isNotEmpty == true ? url : null;
    } catch (_) {
      return null;
    }
  }

  /// Liste des médias publiés (table publicite_media).
  static Future<List<Map<String, dynamic>>> getPubliciteMedia() async {
    try {
      final res = await _dio.get(ApiConfig.publiciteMediaUrl);
      if (res.statusCode != 200) return [];
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return [];
      final list = json['data'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Commentaire sur une publication (table publicite_commentaires).
  static Future<bool> addPubliciteComment({
    required int publiciteId,
    required int clientId,
    required String commentaire,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.publiciteCommentairesUrl,
        data: {
          'publicite_id': publiciteId,
          'client_id': clientId,
          'commentaire': commentaire,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }

  /// Like / unlike une publication (table publicite_likes).
  static Future<bool?> togglePubliciteLike({
    required int publiciteId,
    required int clientId,
    bool remove = false,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.publiciteLikesUrl,
        data: {
          'publicite_id': publiciteId,
          'client_id': clientId,
          'action': remove ? 'remove' : 'add',
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      if (json == null || (json['success'] != true)) return null;
      return json['liked'] as bool?;
    } catch (_) {
      return null;
    }
  }

  /// Partager une publication (table publicite_partages).
  static Future<bool> addPubliciteShare({
    required int publiciteId,
    required int clientId,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.publicitePartagesUrl,
        data: {'publicite_id': publiciteId, 'client_id': clientId},
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }

  /// Produits : mise à jour en base (table products).
  static Future<bool> updateProduct({
    required int id,
    String? name,
    int? priceFr,
    String? description,
    String? imageUrl,
    int? categoryId,
  }) async {
    try {
      final res = await _dio.post(
        ApiConfig.productsUrl,
        data: {
          'action': 'update',
          'id': id,
          'name': name,
          'price_fr': priceFr,
          'description': description,
          'image_url': imageUrl,
          'category_id': categoryId,
        },
      );
      final json = res.data is Map
          ? res.data as Map<String, dynamic>
          : jsonDecode(res.data.toString()) as Map<String, dynamic>?;
      return json != null && (json['success'] == true);
    } catch (_) {
      return false;
    }
  }
}
