/*Highlights a lot of cases. Best used on city-level.osm.pbf*/
create table roads_without_surface as (select id,tags->'highway' as highway,linestring from ways where 
(tags->'highway' = 'motorway' or tags->'highway' = 'motorway_link' or tags->'highway'='trunk' or tags->'highway' = 'trunk_link') and tags ? 'surface'=false);