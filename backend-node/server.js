/**
 * API Node.js - Today Online
 * Remplace l'API PHP - mêmes endpoints, même structure de réponse
 */
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const multer = require('multer');
const pool = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({ origin: '*', methods: ['GET', 'POST', 'OPTIONS'], allowedHeaders: ['Content-Type'] }));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Dossier uploads (accessible en statique)
const uploadsDir = path.join(__dirname, 'uploads', 'publicite');
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ============ AUTH ============
app.all('/api/auth', async (req, res) => {
  try {
    const input = { ...req.body, ...req.query };
    const action = input.action || '';

    if (action === 'login') {
      const telephone = (input.telephone || '').trim();
      const password = (input.password || '').trim();
      if (!telephone || !password) {
        return res.json({ success: false, error: 'Telephone and password required' });
      }
      const [rows] = await pool.execute(
        `SELECT id, full_name, age, phone, email, address, location, location_lat, location_lng, location_label, username, password_hash
         FROM clients WHERE (phone = ? OR email = ?) AND COALESCE(is_active, 1) = 1`,
        [telephone, telephone]
      );
      const user = rows[0];
      const bcrypt = require('bcryptjs');
      if (!user || !(await bcrypt.compare(password, user.password_hash || ''))) {
        return res.json({ success: false, error: 'Invalid credentials' });
      }
      delete user.password_hash;
      const profile = {
        id: parseInt(user.id),
        nom: user.full_name || '',
        age: parseInt(user.age || 0),
        telephone: user.phone || '',
        mail: user.email || '',
        adresseDomicile: user.address || '',
        localisation: user.location_label || user.location || '',
      };
      return res.json({ success: true, profile });
    }

    if (action === 'register') {
      const fullName = (input.nom || input.full_name || '').trim();
      const age = parseInt(input.age || 0);
      const phone = (input.telephone || input.phone || '').trim();
      const email = (input.mail || input.email || '').trim();
      const address = (input.adresseDomicile || input.address || '').trim();
      const locationLabel = (input.localisation || input.location_label || '').trim();
      const password = (input.password || '').trim();

      if (!fullName || !email || !password) {
        return res.json({ success: false, error: 'Missing required fields (nom, email, password)' });
      }

      const [existing] = await pool.execute('SELECT id FROM clients WHERE email = ? OR (phone IS NOT NULL AND phone != "" AND phone = ?)', [email, phone]);
      if (existing.length > 0) {
        return res.json({ success: false, error: 'Email or phone already registered' });
      }

      let username = 'user' + (phone || email).replace(/\D/g, '');
      let [un] = await pool.execute('SELECT id FROM clients WHERE username = ?', [username]);
      let idx = 0;
      while (un.length > 0) {
        username = 'user' + (phone || email).replace(/\D/g, '') + (idx > 0 ? idx : '') + Date.now().toString(36).slice(-4);
        [un] = await pool.execute('SELECT id FROM clients WHERE username = ?', [username]);
        idx++;
      }

      const bcrypt = require('bcryptjs');
      const passwordHash = await bcrypt.hash(password, 10);

      const [result] = await pool.execute(
        `INSERT INTO clients (full_name, age, phone, email, address, location_label, username, password_hash, is_active, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, NOW())`,
        [fullName, age, phone || null, email, address, locationLabel || null, username, passwordHash]
      );
      const id = result.insertId;

      const profile = { id, nom: fullName, age, telephone: phone, mail: email, adresseDomicile: address, localisation: locationLabel };
      return res.json({ success: true, profile });
    }

    res.json({ success: false, error: 'Invalid action' });
  } catch (err) {
    console.error('Auth error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ CATEGORIES ============
app.get('/api/categories', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT id, name, COALESCE(slug, LOWER(REPLACE(REPLACE(name, ' ', '-'), "'", ''))) AS slug
      FROM categories ORDER BY name
    `);
    res.json({ success: true, data: rows });
  } catch (err) {
    console.error('Categories error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PRODUCTS ============
app.get('/api/products', async (req, res) => {
  try {
    const categoryId = req.query.category_id ? parseInt(req.query.category_id) : null;
    let sql = `
      SELECT p.id, p.name, COALESCE(p.price, 0) AS price, COALESCE(p.sale_price, p.price, 0) AS sale_price,
             p.offer_price, COALESCE(p.is_offer, 0) AS is_offer,
             COALESCE(p.image_url, p.image, '') AS image_url, COALESCE(p.description, '') AS description,
             COALESCE(p.category_id, p.category, NULL) AS category_id, p.population, p.offer_id, p.purchase_price, p.created_at
      FROM products p
    `;
    const params = [];
    if (categoryId !== null && categoryId > 0) {
      sql += ' WHERE p.category_id = ? OR p.category = ?';
      params.push(categoryId, categoryId);
    }
    sql += ' ORDER BY p.created_at DESC, p.id DESC';

    const [rows] = await pool.execute(sql, params);
    const data = rows.map(r => {
      const price = parseInt(r.price || 0);
      const salePrice = parseInt(r.sale_price || price);
      const offerPrice = r.offer_price != null ? parseInt(r.offer_price) : null;
      const isOffer = parseInt(r.is_offer || 0);
      return {
        ...r,
        price, sale_price: salePrice, offer_price: offerPrice, is_offer: isOffer,
        price_fr: (isOffer && offerPrice !== null) ? offerPrice : salePrice,
        category_id: r.category_id != null ? parseInt(r.category_id) : null,
      };
    });
    res.json({ success: true, data });
  } catch (err) {
    console.error('Products GET error:', err);
    try {
      const categoryId = req.query.category_id ? parseInt(req.query.category_id) : 0;
      const [rows] = await pool.execute(
        'SELECT p.id, p.name, COALESCE(p.price, 0) AS price, COALESCE(p.image, "") AS image_url, COALESCE(p.description, "") AS description, p.category_id FROM products p' + (categoryId > 0 ? ' WHERE p.category_id = ?' : '') + ' ORDER BY p.id',
        categoryId > 0 ? [categoryId] : []
      );
      const data = rows.map(r => ({ ...r, price_fr: parseInt(r.price || 0), sale_price: parseInt(r.price || 0), offer_price: null, is_offer: 0, population: null }));
      res.json({ success: true, data });
    } catch (e2) {
      res.status(500).json({ success: false, error: err.message });
    }
  }
});

app.post('/api/products', async (req, res) => {
  try {
    const input = req.body;
    const action = input.action || '';

    if (action === 'create') {
      const name = (input.name || '').trim();
      const priceFr = parseInt(input.price_fr || 0);
      const description = (input.description || '').trim();
      const imageUrl = (input.image_url || '').trim();
      const categoryId = input.category_id != null ? parseInt(input.category_id) : null;
      if (!name) return res.json({ success: false, error: 'Name required' });
      const [result] = await pool.execute('INSERT INTO products (name, price_fr, description, image_url, category_id) VALUES (?, ?, ?, ?, ?)', [name, priceFr, description, imageUrl, categoryId]);
      return res.json({ success: true, id: result.insertId });
    }

    if (action === 'update') {
      const id = parseInt(input.id || 0);
      if (id <= 0) return res.json({ success: false, error: 'Invalid id' });
      const updates = [];
      const params = [];
      for (const k of ['name', 'price_fr', 'description', 'image_url', 'category_id']) {
        if (k in input) {
          updates.push(`${k} = ?`);
          params.push(k === 'category_id' ? (input[k] !== null ? parseInt(input[k]) : null) : (k === 'price_fr' ? parseInt(input[k]) : String(input[k])));
        }
      }
      if (updates.length === 0) return res.json({ success: false, error: 'Nothing to update' });
      params.push(id);
      await pool.execute(`UPDATE products SET ${updates.join(', ')} WHERE id = ?`, params);
      return res.json({ success: true });
    }

    res.json({ success: false, error: 'Invalid action' });
  } catch (err) {
    console.error('Products POST error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ ORDERS ============
app.post('/api/orders', async (req, res) => {
  try {
    const input = req.body;
    let clientId = input.client_id ? parseInt(input.client_id) : null;
    const clientTelephone = (input.client_telephone || '').trim();
    const total = parseInt(input.total || 0);
    const paymentMethod = (input.payment_method || 'mobile').trim();
    const items = input.items || [];

    if (total < 0 || !Array.isArray(items) || items.length === 0) {
      return res.json({ success: false, error: 'Invalid order data' });
    }

    if ((!clientId || clientId <= 0) && clientTelephone) {
      const [rows] = await pool.execute('SELECT id FROM clients WHERE phone = ? LIMIT 1', [clientTelephone]);
      if (rows[0]) clientId = rows[0].id;
    }

    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();
      const [ord] = await conn.execute("INSERT INTO orders (client_id, total, status, payment_method, created_at) VALUES (?, ?, 'pending', ?, NOW())", [clientId || 0, total, paymentMethod]);
      const orderId = ord.insertId;
      const stmt = await conn.prepare('INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)');
      for (const item of items) {
        const productId = parseInt(item.product_id || 0);
        const quantity = parseInt(item.quantity || 0);
        const unitPrice = parseInt(item.unit_price || 0);
        if (productId > 0 && quantity > 0) await stmt.execute([orderId, productId, quantity, unitPrice]);
      }
      await conn.commit();
      res.json({ success: true, order_id: orderId });
    } catch (e) {
      await conn.rollback();
      throw e;
    } finally {
      conn.release();
    }
  } catch (err) {
    console.error('Orders error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ CONTENT ============
app.get('/api/content', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, title, image, is_active, created_at FROM content WHERE is_active = 1 ORDER BY created_at DESC');
    res.json({ success: true, data: rows });
  } catch (err) {
    console.error('Content error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ CONTACT ============
app.post('/api/contact', async (req, res) => {
  try {
    const input = req.body;
    const name = (input.name || '').trim();
    const email = (input.email || '').trim();
    const phone = (input.phone || '').trim();
    const message = (input.message || '').trim();
    if (!message) return res.json({ success: false, error: 'Message required' });
    try {
      const [result] = await pool.execute('INSERT INTO contact_messages (name, email, phone, message, created_at) VALUES (?, ?, ?, ?, NOW())', [name, email, phone, message]);
      return res.json({ success: true, id: result.insertId });
    } catch (e) {
      const [cols] = await pool.query("SHOW COLUMNS FROM contact_messages");
      const colNames = cols.map(c => c.Field || c.field);
      const cName = colNames.includes('name') ? 'name' : 'nom';
      const cEmail = colNames.includes('email') ? 'email' : 'mail';
      const cPhone = colNames.includes('phone') ? 'phone' : 'telephone';
      const cMsg = colNames.includes('message') ? 'message' : 'content';
      const [result] = await pool.execute(`INSERT INTO contact_messages (${cName}, ${cEmail}, ${cPhone}, ${cMsg}, created_at) VALUES (?, ?, ?, ?, NOW())`, [name, email, phone, message]);
      return res.json({ success: true, id: result.insertId });
    }
  } catch (err) {
    console.error('Contact error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PAYMENTS ============
app.post('/api/payments', async (req, res) => {
  try {
    const input = req.body;
    const orderId = parseInt(input.order_id || 0);
    const clientId = input.client_id != null ? parseInt(input.client_id) : null;
    const amount = parseInt(input.amount || 0);
    const method = (input.method || 'mobile').trim();
    const status = (input.status || 'completed').trim();
    const items = input.items || [];

    const conn = await pool.getConnection();
    try {
      await conn.beginTransaction();
      const [pay] = await conn.execute('INSERT INTO payments (order_id, client_id, amount, method, status, created_at) VALUES (?, ?, ?, ?, ?, NOW())', [orderId || null, clientId, amount, method, status]);
      const paymentId = pay.insertId;

      const [cols] = await conn.query('SHOW COLUMNS FROM payment_items');
      const colNames = cols.map(c => c.Field || c.field);
      if (colNames.includes('payment_id') && items.length > 0) {
        const colPid = 'payment_id';
        const colProduct = colNames.includes('product_id') ? 'product_id' : 'product_id';
        const colQty = colNames.includes('quantity') ? 'quantity' : 'quantity';
        const colAmount = colNames.includes('amount') ? 'amount' : (colNames.includes('price') ? 'price' : 'amount');
        const stmt = await conn.prepare(`INSERT INTO payment_items (${colPid}, ${colProduct}, ${colQty}, ${colAmount}) VALUES (?, ?, ?, ?)`);
        for (const it of items) {
          await stmt.execute([paymentId, parseInt(it.product_id || 0), parseInt(it.quantity || 0), parseInt(it.amount || 0)]);
        }
      }
      await conn.commit();
      res.json({ success: true, payment_id: paymentId });
    } catch (e) {
      await conn.rollback();
      throw e;
    } finally {
      conn.release();
    }
  } catch (err) {
    console.error('Payments error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ BANNERS ============
app.get('/api/banners', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT id, COALESCE(title, '') AS title, COALESCE(image, '') AS image, COALESCE(link, '') AS link,
             COALESCE(position, 0) AS position, COALESCE(is_active, 1) AS is_active, created_at
      FROM public_banners WHERE COALESCE(is_active, 1) = 1 ORDER BY position ASC, id ASC
    `);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.json({ success: true, data: [] });
  }
});

// ============ OFFERS ============
app.get('/api/offers', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, name, discount, start_date, end_date, is_active, created_at FROM offers WHERE COALESCE(is_active, 1) = 1 ORDER BY id DESC');
    res.json({ success: true, data: rows });
  } catch (err) {
    res.json({ success: true, data: [] });
  }
});

// ============ BRANDS ============
app.get('/api/brands', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, name, COALESCE(slug, "") AS slug, COALESCE(image, "") AS image FROM brands ORDER BY name');
    res.json({ success: true, data: rows });
  } catch (err) {
    res.json({ success: true, data: [] });
  }
});

// ============ SETTINGS ============
app.get('/api/settings', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM settings');
    const out = {};
    for (const r of rows) {
      const key = r.key ?? r.name ?? r.setting_key ?? '';
      const val = r.value ?? r.val ?? r.setting_value ?? '';
      if (key) out[key] = val;
    }
    res.json({ success: true, data: out });
  } catch (err) {
    res.json({ success: true, data: {} });
  }
});

// ============ ABOUT ============
app.get('/api/about', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM about ORDER BY id ASC LIMIT 1');
    res.json({ success: true, data: rows[0] || {} });
  } catch (err) {
    res.json({ success: true, data: {} });
  }
});

// ============ POPULAR ============
app.get('/api/popular', async (req, res) => {
  try {
    const [cols] = await pool.query('SHOW COLUMNS FROM popular');
    const colNames = cols.map(c => c.Field || c.field);
    let rows;
    if (colNames.includes('product_id')) {
      [rows] = await pool.query(`
        SELECT p.id, p.name, COALESCE(p.price, 0) AS price_fr, COALESCE(p.image_url, p.image, '') AS image_url,
               COALESCE(p.description, '') AS description, p.category_id
        FROM popular pop JOIN products p ON p.id = pop.product_id
        ORDER BY pop.position ASC, pop.id ASC LIMIT 20
      `);
    } else {
      [rows] = await pool.query('SELECT id, name, COALESCE(price, 0) AS price_fr, COALESCE(image, "") AS image_url, COALESCE(description, "") AS description, category_id FROM products ORDER BY id DESC LIMIT 12');
    }
    const data = rows.map(r => ({ ...r, price_fr: parseInt(r.price_fr || 0), category_id: r.category_id != null ? parseInt(r.category_id) : null }));
    res.json({ success: true, data });
  } catch (err) {
    res.json({ success: true, data: [] });
  }
});

// ============ PUBLICITE MEDIA ============
app.get('/api/publicite_media', async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT pm.id, pm.client_id, pm.media_type, pm.media_url, pm.thumbnail_url, pm.description,
             pm.likes_count, pm.comments_count, pm.shares_count, pm.is_active, pm.created_at, pm.updated_at,
             COALESCE(c.full_name, CONCAT('Client ', pm.client_id)) AS client_nom, COALESCE(c.email, '') AS client_mail
      FROM publicite_media pm LEFT JOIN clients c ON c.id = pm.client_id
      WHERE COALESCE(pm.is_active, 1) = 1 ORDER BY pm.created_at DESC
    `);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.json({ success: true, data: [] });
  }
});

app.post('/api/publicite_media', async (req, res) => {
  try {
    const input = req.body;
    const action = input.action || '';

    const clientId = input.client_id != null ? parseInt(input.client_id) : null;
    const mediaType = (input.media_type || 'image').trim();
    const mediaUrl = (input.media_url || '').trim();
    const thumbnailUrl = (input.thumbnail_url || '').trim();
    const description = (input.description || '').trim();

    if (!mediaUrl || !clientId || clientId <= 0) {
      return res.json({ success: false, error: 'client_id and media_url required' });
    }

    const [result] = await pool.execute(
      `INSERT INTO publicite_media (client_id, media_type, media_url, thumbnail_url, description, likes_count, comments_count, shares_count, is_active, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, 0, 0, 0, 1, NOW(), NOW())`,
      [clientId, mediaType, mediaUrl, thumbnailUrl, description]
    );
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('Publicite media error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PUBLICITE COMMENTAIRES ============
app.post('/api/publicite_commentaires', async (req, res) => {
  try {
    const input = req.body;
    const publiciteId = parseInt(input.publicite_id || 0);
    const clientId = parseInt(input.client_id || 0);
    const commentaire = (input.commentaire || '').trim();
    if (publiciteId <= 0 || clientId <= 0 || !commentaire) {
      return res.json({ success: false, error: 'publicite_id, client_id and commentaire required' });
    }
    const [result] = await pool.execute('INSERT INTO publicite_commentaires (publicite_id, client_id, commentaire, created_at) VALUES (?, ?, ?, NOW())', [publiciteId, clientId, commentaire]);
    await pool.execute(`UPDATE publicite_media SET comments_count = comments_count + 1, updated_at = NOW() WHERE id = ?`, [publiciteId]);
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('Publicite commentaires error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PUBLICITE LIKES ============
app.all('/api/publicite_likes', async (req, res) => {
  try {
    const input = { ...req.body, ...req.query };
    const action = (input.action || 'add').trim();
    const publiciteId = parseInt(input.publicite_id || 0);
    const clientId = parseInt(input.client_id || 0);
    if (publiciteId <= 0 || clientId <= 0) {
      return res.json({ success: false, error: 'publicite_id and client_id required' });
    }
    if (action === 'remove') {
      await pool.execute('DELETE FROM publicite_likes WHERE publicite_id = ? AND client_id = ?', [publiciteId, clientId]);
      await pool.execute('UPDATE publicite_media SET likes_count = GREATEST(0, likes_count - 1), updated_at = NOW() WHERE id = ?', [publiciteId]);
      return res.json({ success: true, liked: false });
    }
    const [result] = await pool.execute('INSERT IGNORE INTO publicite_likes (publicite_id, client_id, created_at) VALUES (?, ?, NOW())', [publiciteId, clientId]);
    if (result.affectedRows > 0) {
      await pool.execute('UPDATE publicite_media SET likes_count = likes_count + 1, updated_at = NOW() WHERE id = ?', [publiciteId]);
    }
    res.json({ success: true, liked: true });
  } catch (err) {
    console.error('Publicite likes error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PUBLICITE PARTAGES ============
app.post('/api/publicite_partages', async (req, res) => {
  try {
    const input = req.body;
    const publiciteId = parseInt(input.publicite_id || 0);
    const clientId = parseInt(input.client_id || 0);
    if (publiciteId <= 0 || clientId <= 0) {
      return res.json({ success: false, error: 'publicite_id and client_id required' });
    }
    const [result] = await pool.execute('INSERT INTO publicite_partages (publicite_id, client_id, created_at) VALUES (?, ?, NOW())', [publiciteId, clientId]);
    await pool.execute('UPDATE publicite_media SET shares_count = shares_count + 1, updated_at = NOW() WHERE id = ?', [publiciteId]);
    res.json({ success: true, id: result.insertId });
  } catch (err) {
    console.error('Publicite partages error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// ============ PUBLICITE UPLOAD ============
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const fs = require('fs');
    if (!fs.existsSync(uploadsDir)) fs.mkdirSync(uploadsDir, { recursive: true });
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const clientId = req.body?.client_id || 0;
    const ext = (path.extname(file.originalname) || '.jpg').replace(/[^a-zA-Z0-9]/g, '').toLowerCase() || 'jpg';
    cb(null, `pm_${Date.now()}_${clientId}.${ext}`);
  },
});
const upload = multer({ storage });

app.post('/api/publicite_upload', upload.single('file'), (req, res) => {
  try {
    if (!req.file) return res.json({ success: false, error: 'No file' });
    const clientId = parseInt(req.body?.client_id || 0);
    if (clientId <= 0) return res.json({ success: false, error: 'Upload error or client_id required' });
    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const mediaUrl = `${baseUrl}/uploads/publicite/${req.file.filename}`;
    res.json({ success: true, media_url: mediaUrl, file: `uploads/publicite/${req.file.filename}` });
  } catch (err) {
    console.error('Upload error:', err);
    res.status(500).json({ success: false, error: err.message });
  }
});

// Démarrage
app.listen(PORT, () => {
  console.log(`Today API Node.js démarrée sur http://localhost:${PORT}`);
  console.log(`Endpoints: /api/auth, /api/categories, /api/products, /api/orders, etc.`);
});
