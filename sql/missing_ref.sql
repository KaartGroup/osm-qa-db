/*Highlights a lot of cases. Best used on city-level.osm.pbf*/
create table missing_ref as (select id,tags->'highway' as highway,linestring from navi
where tags->'highway' in ('trunk', 'motorway') and tags ? 'ref'=false);