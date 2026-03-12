Today Online - API backend pour la base u836180616_today
=======================================================

1. UPLOAD
   - Copiez tout le dossier "backend" sur votre hébergement (même serveur que phpMyAdmin).
   - Par ex. : public_html/today_api/ avec db_config.php et le dossier api/.

2. URL DE L'API
   - Si votre site est https://votresite.com et vous avez mis le backend dans public_html/today_api/
   alors l'URL de base est : https://votresite.com/today_api/api/

3. FICHIERS (toutes les API pour la relation app ↔ base)
   - db_config.php : connexion MySQL (host, base, user, pass).
   - api/config.php : en-têtes CORS + inclusion db_config.
   - api/categories.php : GET → table categories.
   - api/products.php : GET (?category_id=) → table products. POST action=create|update → products.
   - api/orders.php : POST → tables orders, order_items.
   - api/content.php : GET → table content (is_active=1, Promo du jour).
   - api/auth.php : POST action=login|register → table clients.
   - api/contact.php : POST → table contact_messages (name, email, phone, message).
   - api/payments.php : POST → tables payments, payment_items (order_id, client_id, amount, method, items).
   - api/banners.php : GET → table public_banners.
   - api/offers.php : GET → table offers.
   - api/brands.php : GET → table brands.
   - api/settings.php : GET → table settings (clé-valeur).
   - api/about.php : GET → table about.
   - api/popular.php : GET → table popular (ou products) pour produits populaires.
   - api/publicite_media.php : GET liste, POST création (table publicite_media) - publication média.
   - api/publicite_upload.php : POST multipart (file, client_id) → enregistre dans uploads/publicite/, retourne media_url.
   - api/publicite_commentaires.php : POST → table publicite_commentaires.
   - api/publicite_likes.php : POST action=add|remove → table publicite_likes.
   - api/publicite_partages.php : POST → table publicite_partages.

4. STRUCTURE TABLES ATTENDUES
   - categories : id, name, slug
   - products : id, name, price, image, description, category_id, sale_price, offer_price, is_offer
   - clients : id, full_name, age, phone, email, address, location_label, username, password_hash, is_active, created_at
   - orders : id, client_id, total, status, payment_method, created_at
   - order_items : id, order_id, product_id, quantity, unit_price
   - content : id, title, image, is_active, created_at
   - contact_messages : id, name, email, phone, message, created_at
   - payments : id, order_id, client_id, amount, method, status, created_at
   - payment_items : id, payment_id, product_id, quantity, amount
   - public_banners : id, title, image, link, position, is_active
   - offers : id, name, discount, start_date, end_date, is_active
   - brands : id, name, slug, image
   - settings : key, value (ou name/value)
   - about : id, title, content, image...
   - popular : product_id, position (ou table produits)
   - publicite_media : id, client_id, media_type, media_url, thumbnail_url, description, likes_count, comments_count, shares_count, is_active, created_at, updated_at
   - publicite_commentaires : id, publicite_id, client_id, commentaire, created_at
   - publicite_likes : id, publicite_id, client_id, created_at
   - publicite_partages : id, publicite_id, client_id, created_at

   Adapter les noms de colonnes dans api/*.php si besoin.

5. UPLOAD PUBLICITÉ
   - Créez le dossier uploads/publicite/ (à côté de api/) avec droits d'écriture (chmod 755).
   - Les fichiers uploadés seront accessibles via https://votresite.com/today_api/uploads/publicite/fichier.jpg

6. DANS L'APP FLUTTER
   - Configurez l'URL de base dans lib/src/config/api_config.dart (remplacez par votre URL réelle).
