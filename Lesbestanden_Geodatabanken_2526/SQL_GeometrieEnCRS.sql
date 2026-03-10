
-- Hoe steken we "GEO" in een databank?

-- Opmerking 1: postgis moet geactiveerd zijn.
-- Opmerking 2: Onderstaande grotendeels ook op geo.hogent.be/geoict
-- Opmerking 3: Percelen is afkomstig uit oefening 1 SRID 
-- 		of is een genormaliseerde tabel, afgeleid van verkooptransacties Lichtervelde (zie oefeningen SQL)

-- Geometrie als voorbeeld 
-----------------------------------------------------------------------------------------
--'Campus Mercator' 
--104185.82, 192666.48
--'LINESTRING(104226.71 192681.20, 104203.63 192701.26, 104196.28 192692.90, 104179.55 192705.28, 104145.45 192660.13, 104185.24 192628.36, 104198.62 192644.75, 104206.31 192640.07, 104223.03 192661.47, 104217.01 192667.15, 104217.01 192667.15, 104226.71 192681.20)'
--'POLYGON ((104226.71 192681.2, 104203.63 192701.26, 104196.28 192692.9, 104179.55 192705.28, 104145.45 192660.13, 104185.24 192628.36, 104198.62 192644.75, 104206.31 192640.07, 104223.03 192661.47, 104217.01 192667.15, 104217.01 192667.15, 104226.71 192681.2))'
--
--
--'Campus Schoonmeersen' 
--103209.46, 191780.33
--3.7018725,51.0341725
--
--'Campus Aalst' 
--126408.59,180801.91
--
--'Campus Ledeganck'
--104823.96 192071.11
--'POINT (3.7246366 51.0370270)'
--'Polygon ((104750.97 192089.38, 104836.28 192141.22, 104904.48 192027.38, 104783.95 192023.41, 104750.97 192089.38))'
--
--'Route Mercator <--> Schoonmeersen' 
--104185.82, 192666.48
--104308.30, 192719.33
--104431.36, 192610.98
--104181.23, 192153.52
--103854.86, 192002.37
--103817.40, 191841.86
--103433.51, 191970.27
--103209.46,191780.33
-----------------------------------------------------------------------------------------


-----------------------------------------------------------------------------------------
-- 1. Formaatconversies
-----------------------------------------------------------------------------------------
select id, geom
from percelen p;

select id, geom, 
	st_astext(geom), st_asgeojson(geom) -- eenvoudiger om coördinaten te kopiëren. 
from percelen p;


-----------------------------------------------------------------------------------------
-- 2. GEOMETRY CONSTRUCTORS: Punten, lijnen en polygonen
-----------------------------------------------------------------------------------------

-- Punten
select 'Campus Mercator' as campus,  st_point(104185.82,192666.48);
select 'Campus Mercator' as campus,  st_point(104185.82,192666.48, 31370); -- Lambert-72

select 'Campus Mercator' as campus,  st_point(104185.82,192666.48, 31370)
union 
select 'Campus Schoonmeersen', st_point(103209.46,191780.33, 31370);

-- LineString

select ST_MakeLine(st_point(104185.82,192666.48, 31370), st_point(103209.46,191780.33, 31370));

select ST_MakeLine(array[st_point(104185.82,192666.48, 31370),
                                      st_point(104308.30, 192719.33, 31370),
                                      st_point(104431.36, 192610.98, 31370),
                                      st_point(104181.23, 192153.52, 31370),
                                      st_point(103854.86, 192002.37, 31370),
                                      st_point(103817.40, 191841.86, 31370),
                                      st_point(103433.51, 191970.27, 31370),
                                      st_point(103209.46,191780.33, 31370)]);
                                      


-- Polygon (o.b.v. linestring)

select  ST_MakePolygon('LINESTRING(1 1, 10 1, 10 10, 1 10, 1 1)');
select  ST_Polygon('LINESTRING(1 1, 10 1, 10 10, 1 10, 1 1)'::geometry, 4326);  -- vereist SRID

                                     
select 'Campus Mercator' as campus,  st_polygon('LINESTRING(104226.71 192681.20, 104203.63 192701.26, 104196.28 192692.90, 
	104179.55 192705.28, 104145.45 192660.13, 104185.24 192628.36, 104198.62 192644.75, 104206.31 192640.07, 104223.03 192661.47, 
	104217.01 192667.15, 104217.01 192667.15, 104226.71 192681.20)'::geometry, 31370); 
	


-- Algemene functie
select 'Campus Mercator' as campus,  st_geomfromtext('Point(104185.82 192666.48)', 31370);

select 'Route' as omschrijving,  st_geomfromtext('LINESTRING (104185.82 192666.48, 104308.3 192719.33, 104431.36 192610.98, 104181.23 192153.52, 103854.86 192002.37, 103817.4 191841.86, 103433.51 191970.27, 103209.46 191780.33)', 31370);

select 'Campus Mercator' as campus,  st_geomfromtext('POLYGON ((104226.71 192681.2, 104203.63 192701.26, 104196.28 192692.9, 104179.55 192705.28, 104145.45 192660.13, 104185.24 192628.36, 104198.62 192644.75, 104206.31 192640.07, 104223.03 192661.47, 104217.01 192667.15, 104226.71 192681.2))', 31370);


-- Enkele aanvullingen
-- Bij aanmaken lijnen is volgorde van punten belangrijk.
-- Bij aanmaken polygonen: Input geometries must be closed LineStrings
with foo as ( -- vier willekeurige punten
	select 1 as id, st_point(104185,192666, 31370) as geom
	union 
	select 2 as id, st_point(104285,192666, 31370)
	union 
	select 3 as id, st_point(104220,192700, 31370)
	union 
	select 4 as id, st_point(104185,192766, 31370)
	union 
	select 5 as id, st_point(104185,192666, 31370)
)

--select * -- bekijk volgorde id
--select st_makeLine(foo.geom)
--select ST_MakeLine(foo.geom ORDER BY id)
select st_makePolygon(ST_MakeLine(foo.geom ORDER BY id)) -- ERROR: lwpoly_from_lwlines: shell must be closed
from foo;


-----------------------------------------------------------------------------------------
-- CRS
-----------------------------------------------------------------------------------------

-- Definiëren bij aanmaak tabel
create table if not exists campus (
  gid serial PRIMARY KEY,
  naam VARCHAR (50) NOT NULL,
  geom GEOMETRY(POINT, 4326));
  
 select *
 from campus;

-- Hoe precieser, hoe beter ... 
INSERT INTO campus (naam, geom)
values ('Campus Schoonmeersen', st_point(3.7018725,51.0341725)),
  ('Mercator', st_point(104185.82,192666.48, 31370)),
  ('Campus Aalst', st_point(126408.59,180801.91)),
  ('Campus Ledeganck', st_geomfromtext('Polygon ((104750.97 192089.38, 104836.28 192141.22, 104904.48 192027.38, 
	104783.95 192023.41, 104750.97 192089.38))', 31370));

select st_astext(st_centroid(st_geomfromtext('Polygon ((104750.97 192089.38, 104836.28 192141.22, 104904.48 192027.38, 
	104783.95 192023.41, 104750.97 192089.38))', 31370)));
 
-- Foutmelding: SQL Error [22023]: ERROR: Geometry SRID (31370) does not match column SRID (4326)
-- Foutmelding: SQL Error [22023]: ERROR: Geometry type (Polygon) does not match column type (Point)

INSERT INTO campus (naam, geom)
values ('Campus Schoonmeersen', st_point(3.7018725,51.0341725)),
  ('Mercator', st_transform(st_point(104185.82,192666.48, 31370), 4326)),
  ('Campus Aalst', st_point(126408.59,180801.91)),
  ('Campus Ledeganck', st_geomfromtext('POINT (3.7246366 51.0370270)', 4326));

select *
from campus; 

-- CRS Opvragen

select find_srid('public', 'campus', 'geom'); -- van tabel

select *, st_srid(geom) -- van kolom
from campus;


-- CRS wijzigen

UPDATE campus
SET geom = st_transform(geom, 4326)
WHERE naam like '%Aalst';

-- Het resultaat blijkt echter nog niet correct te zijn.
select *, st_srid(geom)
from campus;

-- We zeggen in feite transformeer geom in 4326 naar 4326. Blijft dus hetzelfde.
-- We moeten expliciet zeggen dat de coordinaten in feite in 31370 staan.

UPDATE campus
SET geom = st_transform(ST_SetSRID(geom, 31370), 4326) -- Lees: intepreteer eerst als Lambert, en zet daarna  om naar WGS84.
WHERE naam like '%Aalst';

-- SRID aanpassen
select find_srid('public', 'campus', 'geom');

SELECT UpdateGeometrySRID('public', 'campus', 'geom', 31370); -- CRS tabel aanpassen

SELECT Find_SRID('public', 'campus', 'geom'); --Controle wijziging

-- SRID van kolom wordt autmatisch aangepast
select gid, 
	geom, 
	st_srid(geom), 
	st_transform(geom, 31370),
	st_transform(st_setsrid(geom, 4326), 31370)
from campus;

-- Probleem: PostGIS beschouwt de SRID van de kolommen als Lambert-72, maar de coördinaten zijn nog steeds dezelfde waarden.

UPDATE campus
SET geom = st_transform(ST_SetSRID(geom, 4326), 31370);

select *
from campus;

-----------------------------------------------------------------------------------------
-- Ruimtelijke index
-----------------------------------------------------------------------------------------
CREATE INDEX campus_geom_idx 
ON campus 
USING GIST (geom);

ALTER DATABASE template1 REFRESH COLLATION VERSION;

ALTER DATABASE voorbeeld REFRESH COLLATION VERSION;