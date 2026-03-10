# Dag 1: Backend API + Database

**Doel:** Een werkende REST API bouwen die geodata uit PostgreSQL/PostGIS serveert.

---

## Overzicht

Vandaag leer je:
- Express.js web server opzetten
- REST API routes maken (GET)
- Asynchrone code met async/await
- PostgreSQL database verbinding
- Geodata opslaan en ophalen met PostGIS
- Environment variables voor configuratie
- CORS middleware

**Eindresultaat:** Een API op `http://localhost:3000/api/locaties` die je kunt testen met de REST Client extensie in VS Code.

---

## Leerdoelen

Na vandaag kun je:
1. Een Express server opzetten met middleware
2. REST API endpoints maken voor CRUD operaties
3. Async/await gebruiken voor database queries
4. PostGIS geodata opslaan en ophalen
5. Environment variables veilig beheren
6. Je API testen met de REST Client extensie in VS Code

---

## Lesplan

### Blok 1: Fundamentals
- Module systeem & NPM
- Eerste Express server
- Routes & HTTP methods
- Middleware & logging
- Environment variables (.env)
- CORS setup

### Blok 2: Asynchrone Code
- Waarom asynchroon?
- Promises (.then/.catch)
- async/await
- Error handling (try/catch)
- Async routes in Express

### Pauze

### Blok 3: Database Connectie
- PostgreSQL library (pg)
- Database connectie pool
- Queries uitvoeren
- PostGIS geodata
- Parameterized queries (SQL injection preventie)

### Blok 4: Complete REST API
- GET - Alle plekken
- GET - Eén plek
- Testen met REST Client

---

## Aan de slag

Volg de implementatiestappen in [STAPPEN.md](STAPPEN.md).

### Stap 1: Database Setup

1. Maak een nieuwe database aan genaamd `mijnlocaties` in DBeaver
2. Open een SQL-editor op die database en voer uit:
   ```sql
   CREATE EXTENSION postgis;
   ```
3. Open `starter-template/database/schema.sql` en voer de inhoud uit in dezelfde SQL-editor

### Stap 2: Project Setup

```bash
cd starter-template
npm install
```

Dit installeert:
- `express` - Web framework
- `pg` - PostgreSQL client
- `dotenv` - Environment variables
- `cors` - Cross-Origin Resource Sharing
- `nodemon` - Auto-restart (dev dependency)

### Stap 3: Configureer Environment

```bash
# Kopieer .env.example naar .env
cp .env.example .env

# Bewerk .env met jouw database credentials
```

**LET OP:** Voeg `.env` NOOIT toe aan Git! Dit bestand bevat wachtwoorden.

### Stap 4: Start de server

```bash
# Development mode (auto-restart)
npm run dev

# Of normale start
npm start
```

Server draait op: http://localhost:3000

---

## Opdrachten

### Minimale Vereisten

Bouw een REST API met deze endpoints:

- `GET /api/locaties` - Haal alle plekken op
- `GET /api/locaties/:id` - Haal één plek op

> **POST, PUT en DELETE** worden toegevoegd in dag 3 en dag 4, wanneer de frontend ze nodig heeft.

**Acceptance criteria:**
- Beide GET endpoints werken
- Geodata correct opgeslagen in PostGIS
- Error handling op beide routes
- Minimaal 3 testplekken in database
- Getest met REST Client

### Extra Uitdagingen

Als je klaar bent met de basis:

1. **Filter endpoint**: `GET /api/locaties?categorie=restaurant`
2. **Zoek endpoint**: `GET /api/locaties/search?q=café`
3. **Spatial query**: Plekken binnen X km van punt
4. **Statistieken**: `GET /api/stats` - aantal per categorie

---

## Testen met REST Client

Installeer de **REST Client** extensie in VS Code (zoek op `humao.rest-client`).

Open daarna `starter-template/requests.http`. Boven elk request verschijnt een **Send Request** knop. De response verschijnt in een nieuw tabblad naast je code.

Het bestand bevat kant-en-klare requests voor alle endpoints:

```http
@base = http://localhost:3000/api

###
GET {{base}}/locaties

###
GET {{base}}/locaties/1
```

**Verwacht resultaat GET /locaties:** GeoJSON FeatureCollection met alle locaties

**Verwacht resultaat GET /locaties/1:** GeoJSON Feature van één locatie, of `404` als die niet bestaat

---

## Troubleshooting

### "Cannot find module 'express'"
```bash
npm install
```

### "Database connection error"
- Controleer of PostgreSQL draait
- Controleer of de database `mijnlocaties` bestaat in DBeaver
- Verifieer de credentials in `.env`

### "Error: listen EADDRINUSE :::3000"
- Port 3000 is al in gebruik
- Stop andere Node processen of wijzig PORT in `.env`

### "Module build failed"
- Verwijder `node_modules/` en `package-lock.json`
- Run `npm install` opnieuw


---

## Referenties

### Documentatie
- [Express.js](https://expressjs.com/)
- [node-postgres](https://node-postgres.com/)
- [PostGIS](https://postgis.net/)

### Hulpmiddelen
- [REST Client extensie](https://marketplace.visualstudio.com/items?itemName=humao.rest-client) — HTTP requests vanuit VS Code
- `starter-template/requests.http` — kant-en-klare requests voor alle endpoints

---

## Checklist

Controleer of je:

- [ ] Alle packages geïnstalleerd hebt
- [ ] `.env` bestand correct hebt ingevuld
- [ ] Database schema hebt uitgevoerd
- [ ] GET /api/locaties werkt (geeft JSON array terug)
- [ ] GET /api/locaties/:id werkt (geeft 404 als niet gevonden)
- [ ] Minimaal 3 testplekken in database hebt
- [ ] Error handling hebt toegevoegd
- [ ] PostGIS geometry correct opslaat

---

## Volgende Stap

 **Dag 2:** HTML/CSS Frontend met Bootstrap → [../dag-2-frontend/](../dag-2-frontend/)

Na vandaag heb je een werkende backend. Volgende keer bouw je de frontend die deze API gebruikt!
