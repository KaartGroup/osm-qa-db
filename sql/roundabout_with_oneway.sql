create table junction_with_oneway as
(select id,tags->'highway' as highway,linestring from navi where tags->'junction'='roundabout' AND tags->'oneway'='yes');