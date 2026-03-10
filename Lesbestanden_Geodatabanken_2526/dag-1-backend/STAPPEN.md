# Stap-voor-stap: Backend API bouwen

Open de bestanden in `starter-template/` en volg de stappen hieronder. De voorbeeldoplossing staat in `voorbeeldoplossing/` als je vast zit.

---

## Wat is er al klaar?

Open `server.js` — je ziet al heel wat code. Lees het even door voordat je begint:

```js
require('dotenv').config();        // laadt variabelen uit het .env bestand
const express = require('express'); // importeert het Express framework
const cors = require('cors');       // importeert de CORS package

const app = express();             // maakt de Express applicatie aan
const PORT = process.env.PORT || 3000;
```

> `require()` is hoe Node.js modules importeert — vergelijkbaar met `import` in andere talen.
> `express()` geeft een app-object terug. Dat object gebruik je voor alles: routes, middleware, luisteren.

Onderaan staat ook al:

```js
app.listen(PORT, () => {
  console.log(`Server draait op http://localhost:${PORT}`);
});
```

> Dit zorgt ervoor dat de server begint te luisteren op poort 3000. Zonder `app.listen` doet de server niets.

Er staat ook al een home route:

```js
app.get('/', (req, res) => {
  res.json({ message: 'MijnLocaties API is running!' });
});
```

> `app.get('/', ...)` koppelt een functie aan GET-verzoeken naar `/`.
> Die functie krijgt altijd twee parameters: `req` (het binnenkomende verzoek) en `res` (het antwoord dat je terugstuurt).
> `res.json(...)` stuurt een JSON-antwoord terug.

En er is al een `locaties` object met dummy-data in GeoJSON-formaat — hetzelfde formaat dat de database straks levert. Zo is de overstap naar een echte database later naadloos.

---

## Stap 0: Project opstarten

### 0a: Dependencies installeren

```bash
npm install
```

> Dit leest `package.json` en installeert alle packages in de `node_modules` map.
> Je doet dit **eenmalig** — daarna hoeft het niet meer tenzij je nieuwe packages toevoegt.

### 0b: `.env` bestand aanmaken

Maak een bestand `.env` aan in de map `starter-template/` (naast `server.js`) met je databasegegevens:

```
DB_USER=postgres
DB_HOST=localhost
DB_DATABASE=mijnlocaties
DB_PASSWORD=jouw_wachtwoord
DB_PORT=5432
PORT=3000
```

> `.env` bevat gevoelige gegevens (wachtwoorden, API keys) die je **nooit** in git zet.
> `dotenv` laadt deze variabelen automatisch zodat je ze via `process.env.DB_USER` etc. kunt lezen.
> Zie je `require('dotenv').config()` bovenaan `server.js`? Dat activeert dit mechanisme.

### 0c: Server starten

```bash
npm run dev
```

> `nodemon` herstart de server automatisch bij elke bestandswijziging. Handig tijdens ontwikkeling.
> Open `http://localhost:3000` in de browser — je ziet al een JSON-antwoord van de home route.

---

## Deel 1: API met dummy data

We bouwen eerst een werkende API zonder database. Zo leer je Express kennen zonder de extra complexiteit van SQL.

---

## Stap 1: Middleware (`server.js`)

**Wat is middleware?**

Middleware zijn functies die Express uitvoert op *elke* binnenkomende request, vóór de routes. Ze zitten als het ware "in het midden" tussen de request en het antwoord. Je voegt ze toe met `app.use()`.

```
Request → [cors()] → [logging] → [route handler] → Response
```

### 1a: CORS middleware

```js
app.use(cors());
```

> Browsers blokkeren standaard requests naar een andere "origin" (ander domein of andere poort). Dat heet CORS-beveiliging.
> Later draait de frontend op poort 5500 (Live Server) en de API op 3000 — dat zijn twee verschillende origins.
> `cors()` voegt de juiste HTTP-headers toe zodat de browser dit toestaat.

### 1b: Logging middleware (optioneel)

```js
app.use((req, res, next) => {
  console.log(`${req.method} ${req.url}`);
  next();
});
```

> Dit is een zelfgeschreven middleware: een functie met drie parameters `(req, res, next)`.
> `req.method` is het HTTP-werkwoord (GET, POST, ...), `req.url` is het pad.
> **Vergeet `next()` niet** — dit roept de volgende middleware of route aan. Zonder `next()` blijft de request hangen en krijgt de browser nooit een antwoord.

Test: herstart de server en bezoek `http://localhost:3000` — je ziet `GET /` in de terminal.

---

## Stap 2: GET /api/locaties (dummy data)

De starter template heeft al een `locaties` GeoJSON FeatureCollection bovenaan. Stuur die terug als JSON:

```js
app.get('/api/locaties', (req, res) => {
  res.json(locaties);
});
```

> `app.get('/api/locaties', ...)` — de route handler wordt alleen uitgevoerd bij GET-verzoeken naar precies dit pad.
> `res.json(locaties)` zet het JavaScript object om naar een JSON-string en stuurt die terug met de juiste `Content-Type: application/json` header.

**Test** in `requests.http` — klik op **Send Request** boven het eerste verzoek. Je ziet een GeoJSON FeatureCollection met de drie dummy-locaties.

> De response is al in GeoJSON-formaat: een `FeatureCollection` met daarin `Feature`-objecten. Elk feature heeft een `geometry` (met coördinaten) en `properties` (met naam, categorie, etc.). Dit is exact het formaat dat de database straks ook levert — zo hoeft de code later niet te veranderen.

> `requests.http` is een bestand voor de VS Code extensie **REST Client**. Hiermee test je API-verzoeken zonder een externe tool zoals Postman.

---

## Deel 2: Database koppelen

De API werkt. Nu vervangen we de dummy data door echte data uit PostgreSQL.

---

## Stap 3: Database connectie (`database.js`)

Open `database.js` — dit bestand is nog leeg. Hier bouwen we de verbinding met PostgreSQL.

**Wat is een connection pool?**

Een pool is een set van herbruikbare databaseverbindingen. In plaats van bij elke request een nieuwe verbinding te openen (traag), neemt je app er eentje uit de pool, gebruikt die, en geeft ze terug.

### 3a: Maak een connection pool

```js
const { Pool } = require('pg');

const pool = new Pool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_DATABASE,
  password: process.env.DB_PASSWORD,
  port: process.env.DB_PORT
});
```

> We gebruiken `process.env.*` in plaats van hardcoded waarden zoals `'postgres'` en `'mijnwachtwoord'`.
> Zo staan je wachtwoorden nooit in de broncode of in git — alleen in het `.env` bestand dat lokaal blijft.

### 3b: Test de connectie

```js
pool.query('SELECT NOW()', (err) => {
  if (err) {
    console.error('Database connectie mislukt:', err.message);
  } else {
    console.log('Database verbonden!');
  }
});
```

> `SELECT NOW()` is een eenvoudige query die de huidige tijd teruggeeft — puur om te testen of de verbinding werkt.
> Herstart de server (`nodemon` doet dit automatisch) — je ziet "Database verbonden!" in de terminal.

### 3c: Exporteer de pool

```js
module.exports = pool;
```

> `module.exports` maakt de pool beschikbaar voor andere bestanden.
> In `server.js` staat al `const db = require('./database')` — zo importeer je de pool daar.

---

## Stap 4: GeoJSON helpers + GET /api/locaties via database

**Waarom GeoJSON en niet gewoon de database-rij sturen?**

GeoJSON is het standaardformaat voor geodata op het web. Tools zoals Leaflet, Mapbox en QGIS begrijpen het automatisch. Een GeoJSON "Feature" ziet er zo uit:

```json
{
  "type": "Feature",
  "geometry": { "type": "Point", "coordinates": [3.72, 51.05] },
  "properties": { "naam": "Gravensteen", "categorie": "cultuur" }
}
```

Voeg eerst twee helperfuncties toe die database-rijen omzetten naar GeoJSON:

```js
function rowToFeature(row) {
  return {
    type: 'Feature',
    geometry: JSON.parse(row.geometry),
    properties: {
      id: row.id,
      naam: row.naam,
      categorie: row.categorie,
      rating: row.rating,
      bezocht_op: row.bezocht_op,
      notities: row.notities,
      created_at: row.created_at
    }
  };
}

function toFeatureCollection(rows) {
  return {
    type: 'FeatureCollection',
    features: rows.map(rowToFeature)
  };
}
```

> `ST_AsGeoJSON(geom)` (in de SQL query hieronder) zet de PostGIS geometry om naar een JSON-string.
> `JSON.parse(row.geometry)` zet die string weer om naar een JavaScript object — nodig omdat `pg` strings niet automatisch parset.
> Een `FeatureCollection` is gewoon een array van Features verpakt in een envelop — het standaard GeoJSON-formaat voor meerdere objecten.

Vervang dan de dummy data route door een echte database query:

```js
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
```

> `async/await` maakt asynchrone code leesbaar. `await db.query(...)` wacht op het resultaat van de database voordat de code verder gaat.
> `try/catch` vangt databasefouten op en stuurt een foutmelding terug met statuscode `500` (Internal Server Error).
> `result.rows` is een array van rij-objecten — één object per rij uit de database.

---

## Stap 5: GET /api/locaties/:id

Haal één locatie op als GeoJSON Feature:

```js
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
```

> `:id` in het pad is een **route parameter** — de waarde is beschikbaar via `req.params.id`.
> `$1` is een **parameterized query** — de waarde wordt apart meegegeven, nooit rechtstreeks in de SQL-string geplakt. Dit voorkomt SQL injection.
> `result.rows.length === 0` betekent dat er geen rij gevonden werd → statuscode `404` (Not Found).

---

## Klaar? Test je API

Open `requests.http` in VS Code en klik op **Send Request** boven elk verzoek. Controleer:

- `GET /api/locaties` → GeoJSON FeatureCollection met alle locaties uit de database
- `GET /api/locaties/1` → één locatie als GeoJSON Feature
- `GET /api/locaties/999` → `404` foutmelding

> **POST, PUT en DELETE** worden toegevoegd in dag 3 en dag 4, wanneer de frontend ze nodig heeft.
