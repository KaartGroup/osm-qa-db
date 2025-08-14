create table wrong_oneway_tag as(select id,tags->'highway' as highway,linestring from navi
where tags->'highway' != 'residential' and tags->'highway' != 'service' and tags->'oneway'='-1');