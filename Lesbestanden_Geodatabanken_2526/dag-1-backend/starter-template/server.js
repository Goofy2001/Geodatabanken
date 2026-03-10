// MijnLocaties Backend API
// Dag 1: Express + Database

require('dotenv').config();
const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

// ============================================
// DUMMY DATA (tijdelijk, vervang later door database)
// ============================================

// Let op: dit is al in GeoJSON-formaat — hetzelfde formaat dat de database later levert.
// coordinates = [lng, lat] (let op de volgorde: longitude eerst, dan latitude)
const locaties = {
  type: 'FeatureCollection',
  features: [
    {
      type: 'Feature',
      geometry: { type: 'Point', coordinates: [3.7174, 51.0543] },
      properties: { id: 1, naam: 'Café Foyer', categorie: 'restaurant', rating: 5, bezocht_op: '2024-02-12', notities: 'Beste pasta van Gent!', created_at: '2024-02-12T12:00:00.000Z' }
    },
    {
      type: 'Feature',
      geometry: { type: 'Point', coordinates: [3.7125, 51.0353] },
      properties: { id: 2, naam: 'Citadelpark', categorie: 'natuur', rating: 4, bezocht_op: '2024-02-15', notities: 'Mooi park voor wandeling', created_at: '2024-02-15T10:00:00.000Z' }
    },
    {
      type: 'Feature',
      geometry: { type: 'Point', coordinates: [3.7203, 51.0573] },
      properties: { id: 3, naam: 'Gravensteen', categorie: 'cultuur', rating: 5, bezocht_op: '2024-02-01', notities: 'Middeleeuws kasteel', created_at: '2024-02-01T14:00:00.000Z' }
    }
  ]
};

// ============================================
// MIDDLEWARE
// ============================================

// TODO: Voeg CORS middleware toe (zie STAPPEN.md stap 1a)

// TODO: (Optioneel) Voeg logging middleware toe (stap 1b)

// ============================================
// ROUTES
// ============================================

// Home route
app.get('/', (req, res) => {
  res.json({
    message: 'MijnLocaties API is running!',
    endpoints: {
      locaties: '/api/locaties',
      locatieById: '/api/locaties/:id'
    }
  });
});

// TODO: GET /api/locaties - stuur de locaties array terug als JSON (stap 2)

// --- Stap 3: database.js aanmaken ---
// --- Stap 4: bovenstaande route vervangen door een database query ---

// TODO: GET /api/locaties/:id (stap 5)

// EXTRA 
// TODO: GET /api/locaties?categorie=restaurant

// ============================================
// START SERVER
// ============================================

app.listen(PORT, () => {
  console.log(`Server draait op http://localhost:${PORT}`);
});
