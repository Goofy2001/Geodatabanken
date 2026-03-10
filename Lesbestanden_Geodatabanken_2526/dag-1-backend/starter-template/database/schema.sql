-- MijnLocaties Database Schema
-- PostgreSQL + PostGIS

-- Zorg dat PostGIS geactiveerd is
CREATE EXTENSION IF NOT EXISTS postgis;

-- Locaties tabel
CREATE TABLE IF NOT EXISTS locaties (
  id SERIAL PRIMARY KEY,
  naam VARCHAR(200) NOT NULL,
  categorie VARCHAR(50),
  geom GEOMETRY(Point, 4326) NOT NULL,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  bezocht_op DATE,
  notities TEXT,
  foto_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Index op geom voor snellere spatial queries
CREATE INDEX IF NOT EXISTS idx_locaties_geom ON locaties USING GIST (geom);

-- Voorbeeld data (optioneel - uncomment om te gebruiken)
/*
INSERT INTO locaties (naam, categorie, geom, rating, bezocht_op, notities) VALUES
('Café Foyer', 'restaurant', ST_SetSRID(ST_MakePoint(3.7174, 51.0543), 4326), 5, '2024-02-12', 'Beste pasta van Gent!'),
('Citadelpark', 'natuur', ST_SetSRID(ST_MakePoint(3.7125, 51.0353), 4326), 4, '2024-02-15', 'Mooi park voor wandeling'),
('S.M.A.K.', 'cultuur', ST_SetSRID(ST_MakePoint(3.7197, 51.0360), 4326), 4, '2024-01-20', 'Stedelijk Museum voor Actuele Kunst'),
('Gravensteen', 'cultuur', ST_SetSRID(ST_MakePoint(3.7203, 51.0573), 4326), 5, '2024-02-01', 'Middeleeuws kasteel'),
('Overpoortstraat', 'vrienden', ST_SetSRID(ST_MakePoint(3.7158, 51.0454), 4326), 3, '2024-02-10', 'Studentenbuurt');
*/

-- Bekijk alle plekken (voor test)
-- SELECT id, naam, categorie, ST_X(geom) as lng, ST_Y(geom) as lat FROM locaties;
