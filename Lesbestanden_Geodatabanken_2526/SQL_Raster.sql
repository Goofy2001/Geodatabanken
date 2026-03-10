-- Staat normaal ook allemaal op geo.hogent.be/geoict

-- Activeer extensie
create extension postgis_raster; --1x toepassen per databank

---------------------------------------------------
-- Tiles
---------------------------------------------------
-- Wat zit er in een rasterlaag?
select *
from tewerkstelling2019 t ;

-- Er zijn 180 records. Dit zijn de tiles.
select count(rast) --180
from tewerkstelling2019 t;

select st_convexhull(rast)
from tewerkstelling2019 t;

-- Hoe zien deze tiles er uit?

select st_dumpvalues(rast) -- Pixelwaarden 
from tewerkstelling2019 t;

-- Niet iedere tile bevat evenveel pixels.
select st_summarystats(rast)
from tewerkstelling2019 t;

select st_convexhull(rast)
from tewerkstelling2019 t
where t.rid = 45;

with pixels as (
	select rid, (st_pixelaspolygons(rast)).* 
	from tewerkstelling2019 t
)

select rid, st_union(geom)
from pixels
where rid = 45 --selectie anders duurt het te lang. st_convexhull is veel sneller
group by rid;
-- >>> We transformeren de pixels (binnen iedere tegel) naar polygonen (st_pixelaspolygons).
-- >>> Alle pixels groeperen we per tegel.

with pixels as (
	select rid, (st_pixelaspolygons(rast)).* 
	from tewerkstelling2019 t
)

select *
from pixels
where rid = 40;



---------------------------------------------------
-- Features, tegels, pixels en banden
---------------------------------------------------
-- > Ruimtelijke relaties gebeurt in eerste instantie met deze tegels.
-- > Daarom is het belangrijk om na te denken over de tegels.
-- > Merk op dat tewerkstelling maar 1 band bevat. Dit kunnen we dus negeren.

-- (?) Met hoeveel tiles overlapt Lichtervelde?
select r.gid, r.geom, t.* -- er is overlap met 3 tegels: rid 87, 88 en 64
from refgem r 
left join tewerkstelling2019 t on (st_intersects(r.geom, t.rast))
where r.naam like 'Lichtervelde';

-- (?) Kunnen we deze tegels visualiseren?

select r.naam, t.rid, st_convexhull(rast)
	from refgem r 
	left join tewerkstelling2019 t on (st_intersects(r.geom, t.rast))
	where r.naam like 'Lichtervelde';

-- Met welke pixels overlapt Lichtervelde?
with foo as (
	select r.naam, t.rid, (st_pixelaspolygons(rast)).geom
	from refgem r 
	left join tewerkstelling2019 t on (st_intersects(r.geom, t.rast))
	where r.naam like 'Lichtervelde')

select st_union(foo.geom)
from foo
left join refgem r on (st_intersects(foo.geom, r.geom))
where r.naam like 'Lichtervelde';




---------------------------------------------------
-- Rasters bevragen
---------------------------------------------------

-- Er zijn drie manieren (in de praktijk) om één of meerdere pixelwaarden op te halen uit een raster.

-- (1) Puntlocaties
---------------------------------------------------
-- We zijn geïnteresseerd in de pixelwaarde op een specifieke puntlocatie.
-- In QGIS komt dit overneem met "monster rasterwaarden".

-- "St_value: Returns the value of a given band in a given columnx, rowy pixel or at a given geometry point."
-- St_value kijkt dus niet naar tiles, maar rechtstreeks naar de pixel waarmee het puntobject overlapt.

-- (?) Wat is de tewerkstellingswaarde op de centoide van Pelt?
-- (?) Kan je het onderscheid duiden tussen onderstaande queries? Waarom is het nodig om "where st_intersects(...)" te gebruiken?

select 'Pelt' as gemeente, 
	st_value(rast, st_geomfromtext('POINT(223955.01221839388 212191.382523843)', 31370)) as waarde
from tewerkstelling2019 t;

select 'Pelt' as gemeente, 
	st_value(rast, st_geomfromtext('POINT(223955.01221839388 212191.382523843)', 31370)) as waarde
from tewerkstelling2019 t
where st_intersects(rast, st_geomfromtext('POINT(223955.01221839388 212191.382523843)', 31370));


-- (?) Wat als we niet op zoek zijn naar de waarde voor 1 specifieke locatie, maar bijvoorbeeld voor het zwaartepunt van iedere gemeente in Vlaanderen?
-- M.a.w. Wat als we de waarde willen oproepen door twee lagen te koppelen?

-- vb1: Spatial join 
select naam, st_centroid(geom), st_value(rast, st_centroid(refgem.geom))
from refgem
left join tewerkstelling2019 t on (st_intersects(t.rast, refgem.geom))
order by refgem.naam;
-- >>> Ruimtelijke relatie (left join) tussen vectorlaag en rasterlaag.
-- >>> Overlap wordt gecontroleerd met geheel van polygonen. 
-- >>> Probleem: Vectorlaag overlapt met meerdere tegels binnen raster, maar zwaartepunt van polygoon overlapt meer met één tegel (en één pixel).
-- >>> Resultaat: Veel Null waarden waar tegel niet overlapt met centroide.

-- vb2: Spatial join o.b.v. puntlocaties in laag
select naam, st_centroid(geom), st_value(rast, st_centroid(refgem.geom))
from refgem
left join tewerkstelling2019 t on (st_intersects(t.rast, st_centroid(refgem.geom)))
order by refgem.naam;
-- >>> Overlap wordt gecontroleerd met punt. 
-- >>> Punt overlapt met slechts één tegel.

-- vb3: Geen expliciete spatial join
select naam, st_centroid(geom), st_value(rast, st_centroid(refgem.geom))
from refgem, tewerkstelling2019 t
where naam like 'Pelt';
-- >>> De waarde van puntlocatie wordt gecontroleerd met iedere mogelijke tegel
-- >>> Per gemeente 180 mogelijke waarden. Er zal echter maar één niet NULL zijn.

select naam, st_centroid(geom), st_value(rast, st_centroid(refgem.geom))
from refgem, tewerkstelling2019 t
where naam like 'Pelt' and st_intersects(rast, st_centroid(refgem.geom));


-- (2) Gebiedsstatistieken
---------------------------------------------------
-- Als we de kenmerken binnen een polygoon willen becijferen o.b.v. een raster.
-- Meerdere pixelwaarden moeten dus gesynthetiseerd worden.
-- Analoog aan gebiedsstatistieken in QGIS.

-- vb1: We gebruiken een bestaande functie "st_summarystats"
select r.naam, t.rast,
	st_summarystats(st_union(st_clip(t.rast, r.geom)))
from refgem r
left join tewerkstelling2019 t on (st_intersects(t.rast, r.geom))
where r.naam like 'Lichtervelde'
group by r.naam, t.rast; 
-- Resultaat: gebiedsstatistieken (summarystats) per tegel: count, sum, mean, stddev, min, max (per raster band).

-- vb2: We willen gebiedsstatistieken voor de ganse gemeente.
select r.naam, 
	st_summarystats(st_union(st_clip(t.rast, r.geom)))
from refgem r
left join tewerkstelling2019 t on (st_intersects(t.rast, r.geom))
where r.naam like 'Lichtervelde'
group by r.naam; 
-- >>> Zodra er (mogelijk) meerdere tegels betrokken zijn, moet er gegroepeerd worden (group by).


-- (?) Wat als we op zoek zijn naar specifieke statistieken (die geen onderdeel zijn van st_summarystat)
-- We moeten deze dus zelf berekenen.

-- (?) Welke pixels overlappen met perceel (met trans_id 64)?
select p.id, p.trans_id, p.geom, (st_pixelaspolygons(t.rast)).geom -- alle pixels in de tile.
from percelen p
left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
where trans_id = 64;


-- (?) Hoeveel pixels verkrijgen we zo?
with foo as (
select p.id, p.trans_id, p.geom, (st_pixelaspolygons(t.rast)).geom -- alle pixels in de tile.
from percelen p
left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
where trans_id = 64
)

select count(*)
from foo; 
-- >>> 10000 pixels voor één perceel? Onmogelijk, toch?
-- >>> Het bestand werd ingeladen met tegels van 100 op 100 pixels. 
-- >>> Dus alle pixels binnen de tegel worden hierboven in rekening gebracht.
-- >>> Extra filter is nodig, anders hebben we alle pixels binnen tegels. 
-- >>> We gaan in een tweede stap na welke pixels effectief overlappen met het perceel.

-- (?) Nieuwe poging: Welke pixels overlappen met perceel (met trans_id 64)?
with tegels as ( 
	select p.id, p.trans_id, p.geom, st_pixelaspolygons(t.rast) as pixel -- alle pixels in de tile.
	from percelen p
	left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
	where trans_id = 64
)

select id, (pixel).val, (pixel).geom
from tegels
where st_intersects(geom, (pixel).geom);
-- >>>> O.b.v. deze pixels kunnen we bvb een gewogen gemiddelde berekenen.

-- (?) Wat is het gewogen gemiddelde (i.e. waarde telt mee i.f.v. overlappende oppervlakte)?
with tegels as ( 
	select p.id, p.trans_id, p.geom, st_pixelaspolygons(t.rast) as pixel -- alle pixels in de tile.
	from percelen p
	left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
	where trans_id = 64
), 
gewichten as (

	select id,  
		(pixel).val, 
		st_area(st_intersection((pixel).geom, geom)) as overlap
	from tegels
	where st_intersects(geom, (pixel).geom)
	)

select id, sum(vaL*overlap)/sum(overlap) as gewgem
from gewichten
group by id;
-- >>> In bovenstaand voorbeeld was er maar overlap met één tegel.

-- (?) Wat als onze polygoon overlapt met meerdere tegels?
select p.id, p.trans_id, p.geom, (st_pixelaspolygons(st_clip(st_union(t.rast), p.geom))).*
from percelen p
left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
where trans_id = 64
group by p.id, p.trans_id, p.geom;
-- >>> In dit geval, is een werkwijze om de tegels eerst samen te voegen. 
-- >>> Vandaar st_union
-- >>> St_clip om effectief enkel diegene te hebben binnen het perceel.


-- >>> Opmerking: clip neemt enkel die pixels mee waarvan zwaartepunt in geometrie gelegen zijn.
-- >>> Als alternatief voor st_clip, gebruiken we beter intersection
select p.id, p.trans_id, p.geom, st_intersection(st_union(t.rast), p.geom)
from percelen p
left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
where trans_id = 64
group by p.id, p.trans_id, p.geom;

-- (?) Laat ons nu opnieuw het gewogen gemiddelde berekenen.
with foo as (
		select p.id, p.trans_id, p.geom, st_intersection(st_union(t.rast), p.geom) as pixel
	from percelen p
	left join tewerkstelling2019 t on (st_intersects(p.geom, t.rast))
	where trans_id = 64
	group by p.id, p.trans_id, p.geom
	),
	gewichten as (

	select id,  
		(pixel).val, 
		st_area(st_intersection((pixel).geom, geom)) as overlap
	from foo
	where st_intersects(geom, (pixel).geom)
	)

select id, sum(val*overlap)/sum(overlap) as gewgem
from gewichten
group by id;

-- (3) Raster naar vector omzetten
---------------------------------------------------
-- Aangezien we het gewoon zijn om te werken met vectordata, kunnen we alle pixels ook omzetten naar punten of polygonen.

-- (?) Kunnen we de pixels omzetten naar punten
create materialized view tewerkstellingpunten as (
	select (st_pixelascentroids(rast)).*
	from tewerkstelling2019 t 
);
-- >>> Iedere centroide van een pixel wordt bewaard als puntobject.

select *
from tewerkstellingpunten;
