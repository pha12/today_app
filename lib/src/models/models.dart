class Category {
  final int id;
  final String name;
  final String slug;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
  });
}

class Product {
  final int id;
  final String name;
  final int priceFr; /// Prix affiché (offer_price si promo, sinon sale_price)
  final int salePrice; /// Prix de vente (sale_price de la table)
  final int? offerPrice; /// Prix promo si isOffer
  final bool isOffer; /// En promo (is_offer de la table)
  final String imageUrl;
  final String description;
  final int? categoryId;
  final String? population; /// Public cible (Homme/Femme/Enfant/Général)

  const Product({
    required this.id,
    required this.name,
    required this.priceFr,
    this.salePrice = 0,
    this.offerPrice,
    this.isOffer = false,
    required this.imageUrl,
    required this.description,
    this.categoryId,
    this.population,
  });
}

/// Élément de la table content (Promo du jour sur la home).
class ContentItem {
  final int id;
  final String title;
  final String imageUrl;

  const ContentItem({
    required this.id,
    required this.title,
    required this.imageUrl,
  });
}

class CartLine {
  final Product product;
  final int qty;

  const CartLine({
    required this.product,
    required this.qty,
  });
}

class UserProfile {
  final int? id; // ID client en base (pour orders.client_id)
  final String nom;
  final int age;
  final String telephone;
  final String mail;
  final String adresseDomicile;
  final String localisation;
  final String password; // Mot de passe pour le login

  const UserProfile({
    this.id,
    required this.nom,
    required this.age,
    required this.telephone,
    required this.mail,
    required this.adresseDomicile,
    required this.localisation,
    required this.password,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'nom': nom,
        'age': age,
        'telephone': telephone,
        'mail': mail,
        'adresseDomicile': adresseDomicile,
        'localisation': localisation,
        'password': password,
      };

  static UserProfile? fromJson(Map<String, Object?> json) {
    try {
      return UserProfile(
        id: json['id'] != null ? (json['id'] is int ? json['id'] as int : int.tryParse(json['id'].toString())) : null,
        nom: (json['nom'] as String?) ?? '',
        age: (json['age'] as int?) ?? (json['age'] != null ? int.parse(json['age'].toString()) : 0),
        telephone: (json['telephone'] as String?) ?? '',
        mail: (json['mail'] as String?) ?? '',
        adresseDomicile: (json['adresseDomicile'] as String?) ?? '',
        localisation: (json['localisation'] as String?) ?? '',
        password: (json['password'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}

