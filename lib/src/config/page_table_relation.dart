/// Relation directe : chaque page de l'app ↔ table(s) de la base u836180616_today.
///
/// API disponibles : categories, products, auth, orders, content, contact, payments,
/// banners, offers, brands, settings, about, popular.
///
/// | Page / usage        | Table(s)                  | API (méthode)                    |
/// |---------------------|---------------------------|----------------------------------|
/// | home_page           | products, categories, content | getProducts, getCategories, getContent |
/// | Promo du jour       | content                   | getContent                       |
/// | product_detail_page | products                  | (état)                           |
/// | cart_page           | orders, order_items       | createOrder                      |
/// | payment_page        | orders, order_items, payments | createOrder, recordPayment   |
/// | account_page        | clients                   | register (auth.php)              |
/// | login_page          | clients                   | login (auth.php)                 |
/// | Contact             | contact_messages          | sendContact                      |
/// | Bannières           | public_banners            | getBanners                       |
/// | Offres / Marques    | offers, brands            | getOffers, getBrands             |
/// | Paramètres / À propos | settings, about         | getSettings, getAbout            |
/// | Produits populaires | popular                   | getPopular                       |
const bool _pageTableRelationDoc = true;
