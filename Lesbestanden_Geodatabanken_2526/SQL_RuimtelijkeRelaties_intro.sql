-- Hoe gebruiken we "GEO"?
SELECT updateGeometrysrid('public','percelen','geom',31370)
FROM percelen;

-- Meetfuncties en Geometrische functies
select id, st_area(geom), st_perimeter(geom)
from percelen;

select id, geom, st_centroid(geom)
from percelen;

select id, geom, st_buffer(geom, 20)
from percelen;

-- afstand tussen twee percelen
select p1.id, p1.geom, 
	p2.id, p2.geom, 
	round((st_distance(p1.geom, p2.geom)/1000)::numeric, 2),
	round((st_maxdistance(p1.geom, p2.geom)/1000)::numeric, 2),
	st_longestline(p1.geom, p2.geom),
	round((st_length(st_longestline(p1.geom, p2.geom))/1000)::numeric, 2)
from percelen p1, percelen p2
where p1.id = 2174 and p2.id = 12736;

select st_point(3.1416903353120866,51.027476030551846, 4326); -- kerk

select *
from percelen 
where st_distance(geom, st_transform(st_point(3.1416903353120866,51.027476030551846, 4326), 31370)) < 500;

select *
from percelen 
where st_dwithin(geom, st_transform(st_point(3.1416903353120866,51.027476030551846, 4326), 31370), 500);






