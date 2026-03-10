// Database Connection
// PostgreSQL + PostGIS

require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_DATABASE,
  password: process.env.DB_PASSWORD,
  port: process.env.DB_PORT
});

// Test de connectie
pool.query('SELECT NOW()', (err) => {
  if (err) {
    console.error('Database connectie mislukt:', err.message);
  } else {
    console.log('Database verbonden!');
  }
});

module.exports = pool;
