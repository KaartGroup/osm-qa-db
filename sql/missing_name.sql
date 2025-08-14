/*Highlights a lot of cases. Best used on city-level.osm.pbf*/
create table missing_name as (select id,tags->'highway' as highway,linestring from navi
where tags->'highway' = 'primary' and tags ? 'name'=false);