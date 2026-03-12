/// Configuration de l'API backend.
///
/// Produits : relation home_page → API produits (URL directe).
class ApiConfig {
  /// URL de base du backend (sans slash final).
  static const String baseUrl = 'http://localhost:58675';

  /// URL de base du site pour les images (uploads/).
  static const String imageBaseUrl = 'http://localhost:58675';

  /// API produits — relation home_page / liste produits (URL directe).
  static const String productsApiUrl =
      'https://testetodayonligne.todayonlineshop.com/admin/api_products.php';
  /// Base des URLs d'images produits (uploads/).
  static const String productsImageBaseUrl =
      'https://testetodayonligne.todayonlineshop.com';

  static String get categoriesUrl => '$baseUrl/api/categories';
  static String get productsUrl => productsApiUrl;
  static String get authUrl => '$baseUrl/api/auth';
  static String get ordersUrl => '$baseUrl/api/orders';
  static String get contentUrl => '$baseUrl/api/content';
  static String get contactUrl => '$baseUrl/api/contact';
  static String get paymentsUrl => '$baseUrl/api/payments';
  static String get bannersUrl => '$baseUrl/api/banners';
  static String get offersUrl => '$baseUrl/api/offers';
  static String get brandsUrl => '$baseUrl/api/brands';
  static String get settingsUrl => '$baseUrl/api/settings';
  static String get aboutUrl => '$baseUrl/api/about';
  static String get popularUrl => '$baseUrl/api/popular';
  static String get publiciteMediaUrl => '$baseUrl/api/publicite_media';
  static String get publiciteCommentairesUrl =>
      '$baseUrl/api/publicite_commentaires';
  static String get publiciteLikesUrl => '$baseUrl/api/publicite_likes';
  static String get publicitePartagesUrl => '$baseUrl/api/publicite_partages';
  static String get publiciteUploadUrl => '$baseUrl/api/publicite_upload';
}
