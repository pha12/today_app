/**
 * Configuration base de données MySQL - Today Online
 * Utilise les variables d'environnement ou les valeurs par défaut
 */
const mysql = require('mysql2/promise');

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'u836180616_today',
  user: process.env.DB_USER || 'u836180616_today',
  password: process.env.DB_PASS || '',
  charset: 'utf8mb4',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

module.exports = pool;
