// MijnLocaties Backend API
// Dag 1: Voorbeeldoplossing

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const db = require('./database');
const { rowToFeature, toFeatureCollection } = require('./geojson');

const app = express();
const PORT = process.env.PORT || 3000;

// ============================================
// MIDDLEWARE
// ============================================

app.use(cors());

// Logging
app.use((req, res, next) => {
  console.log(`${req.method} ${req.url}`);
  next();
});

// ============================================
// ROUTES
// ============================================

// Home
app.get('/', (req, res) => {
  res.json({ message: 'MijnLocaties API is running!' });
});

// GET alle locaties
app.get('/api/locaties', async (req, res) => {
  try {
    const result = await db.query(`
      SELECT id, naam, categorie,
             ST_AsGeoJSON(geom) AS geometry,
             rating, bezocht_op, notities, created_at
      FROM locaties
    `);
    res.json(toFeatureCollection(result.rows));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET één locatie
app.get('/api/locaties/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await db.query(`
      SELECT id, naam, categorie,
             ST_AsGeoJSON(geom) AS geometry,
             rating, bezocht_op, notities, created_at
      FROM locaties WHERE id = $1
    `, [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Locatie niet gevonden' });
    }
    res.json(rowToFeature(result.rows[0]));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ============================================
// EXTRA UITDAGINGEN
// ============================================

// EXTRA 1: Filter op categorie — GET /api/locaties?categorie=restaurant
// LET OP: dit is geen nieuwe route, maar een vervanging van GET /api/locaties hierboven.
// Je kunt niet twee routes met hetzelfde pad registreren — de tweede wordt nooit bereikt.
// Vervang de bestaande route door deze versie:
//
// app.get('/api/locaties', async (req, res) => {
//   try {
//     const { categorie } = req.query;
//     let queryText = `
//       SELECT id, naam, categorie,
//              ST_AsGeoJSON(geom) AS geometry,
//              rating, bezocht_op, notities, created_at
//       FROM locaties
//     `;
//     const params = [];
//     if (categorie) {
//       queryText += ' WHERE categorie = $1';
//       params.push(categorie);
//     }
//     const result = await db.query(queryText, params);
//     res.json(toFeatureCollection(result.rows));
//   } catch (err) {
//     res.status(500).json({ error: err.message });
//   }
// });

// EXTRA 2: Zoeken op naam — GET /api/locaties/search?q=café
// LET OP: deze route moet BOVEN GET /api/locaties/:id staan!
app.get('/api/locaties/search', async (req, res) => {
  try {
    const { q } = req.query;
    if (!q) {
      return res.status(400).json({ error: 'Query parameter "q" is verplicht' });
    }
    const result = await db.query(`
      SELECT id, naam, categorie,
             ST_AsGeoJSON(geom) AS geometry,
             rating, bezocht_op, notities, created_at
      FROM locaties
      WHERE naam ILIKE $1
    `, [`%${q}%`]);
    res.json(toFeatureCollection(result.rows));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// EXTRA 3: Spatial query — GET /api/locaties/nabij?lat=51.054&lng=3.717&km=2
// LET OP: deze route moet BOVEN GET /api/locaties/:id staan!
app.get('/api/locaties/nabij', async (req, res) => {
  try {
    const { lat, lng, km } = req.query;
    if (!lat || !lng || !km) {
      return res.status(400).json({ error: 'Parameters lat, lng en km zijn verplicht' });
    }
    const result = await db.query(`
      SELECT id, naam, categorie,
             ST_AsGeoJSON(geom) AS geometry,
             rating, bezocht_op, notities, created_at,
             ROUND(ST_Distance(geom::geography, ST_MakePoint($2, $1)::geography) / 1000, 2) AS afstand_km
      FROM locaties
      WHERE ST_DWithin(geom::geography, ST_MakePoint($2, $1)::geography, $3 * 1000)
      ORDER BY afstand_km
    `, [lat, lng, km]);
    res.json(toFeatureCollection(result.rows));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// EXTRA 4: Statistieken — GET /api/stats
app.get('/api/stats', async (req, res) => {
  try {
    // Voer beide queries parallel uit in plaats van na elkaar,
    // zodat de database ze tegelijk kan verwerken (sneller)
    const [totaalResult, categorieResult] = await Promise.all([
      db.query(`SELECT COUNT(*) AS totaal FROM locaties`),
      db.query(`SELECT categorie, COUNT(*) AS aantal FROM locaties GROUP BY categorie ORDER BY aantal DESC`)
    ]);
    res.json({
      totaal: parseInt(totaalResult.rows[0].totaal),
      per_categorie: categorieResult.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ============================================
// START SERVER
// ============================================

app.listen(PORT, () => {
  console.log(`Server draait op http://localhost:${PORT}`);
});
