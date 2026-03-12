# API Node.js - Today Online

Remplace l'API PHP. Même structure de réponses, compatible avec l'app Flutter.

## Installation

```bash
cd backend-node
npm install
```

## Configuration

1. Copiez `.env.example` en `.env`
2. Remplissez les variables (mêmes valeurs que `backend/db_config.php`) :
   - `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASS`
   - `PORT` (défaut: 3000)

## Démarrage

```bash
npm start
# ou en mode développement avec rechargement :
npm run dev
```

L'API écoute sur `http://localhost:3000`

## Endpoints (préfixe /api/)

| Route | Méthode | Description |
|-------|---------|-------------|
| /api/auth | POST | login, register |
| /api/categories | GET | Liste catégories |
| /api/products | GET/POST | Produits (create, update) |
| /api/orders | POST | Créer commande |
| /api/content | GET | Promo du jour |
| /api/contact | POST | Formulaire contact |
| /api/payments | POST | Enregistrer paiement |
| /api/banners | GET | Bannières |
| /api/offers | GET | Offres |
| /api/brands | GET | Marques |
| /api/settings | GET | Paramètres |
| /api/about | GET | À propos |
| /api/popular | GET | Produits populaires |
| /api/publicite_media | GET/POST | Publications |
| /api/publicite_commentaires | POST | Commentaires |
| /api/publicite_likes | POST | Likes |
| /api/publicite_partages | POST | Partages |
| /api/publicite_upload | POST | Upload fichier (multipart) |

## Uploads

Les fichiers uploadés sont stockés dans `uploads/publicite/` et accessibles via `/uploads/publicite/nom_fichier`.
