import '../models/models.dart';

class MockData {
  static const categories = <Category>[
    Category(id: 4, name: 'Cameras', slug: 'cameras'),
    Category(id: 6, name: 'Électroménager', slug: 'electromenager'),
    Category(id: 7, name: 'Électronique', slug: 'electronique'),
    Category(id: 8, name: 'Électronique / accessoires', slug: 'electronique-accessoires'),
    Category(id: 9, name: 'Matériel sportif', slug: 'materiel-sportif'),
    Category(id: 12, name: 'Sac Femmes', slug: 'sac-femmes'),
    Category(id: 16, name: 'Vêtements', slug: 'vetements'),
    Category(id: 17, name: 'Watches', slug: 'watches'),
    Category(id: 18, name: 'Pharmacie', slug: 'pharmacie'),
  ];

  static const products = <Product>[
    Product(
      id: 1,
      name: 'Pince à main',
      priceFr: 1500,
      salePrice: 1500,
      imageUrl:
          'https://images.unsplash.com/photo-1585386959984-a41552231693?auto=format&fit=crop&w=800&q=60',
      description: 'Un accessoire simple et efficace pour la maison.',
      categoryId: 6,
    ),
    Product(
      id: 2,
      name: 'Sac à main élégant',
      priceFr: 1600,
      salePrice: 1880,
      offerPrice: 1600,
      isOffer: true,
      imageUrl:
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=800&q=60',
      description: 'Sac moderne et élégant, parfait pour le quotidien.',
      categoryId: 12,
    ),
    Product(
      id: 3,
      name: 'Ventilateur rechargeable',
      priceFr: 14660,
      imageUrl:
          'https://images.unsplash.com/photo-1598805617977-63e8b65b7b7d?auto=format&fit=crop&w=800&q=60',
      description: 'Ventilateur compact, autonomie longue durée.',
      categoryId: 6,
    ),
    Product(
      id: 4,
      name: 'Étagère à chaussures 10 niveaux',
      priceFr: 3620,
      imageUrl:
          'https://images.unsplash.com/photo-1598928506311-c55ded91a20c?auto=format&fit=crop&w=800&q=60',
      description: 'Rangez vos chaussures proprement, montage facile.',
      categoryId: 6,
    ),
    Product(
      id: 5,
      name: 'Laptop Core i7',
      priceFr: 71550,
      imageUrl:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=800&q=60',
      description: 'Performance élevée pour travail et études.',
      categoryId: 7,
    ),
    Product(
      id: 6,
      name: 'Laptop Core i5',
      priceFr: 51750,
      imageUrl:
          'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?auto=format&fit=crop&w=800&q=60',
      description: 'Bon rapport qualité/prix pour tous les jours.',
      categoryId: 7,
    ),
  ];
}

