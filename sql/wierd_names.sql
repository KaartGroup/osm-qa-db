create table wierd_names as(
select id,tags->'highway' as highway,linestring from navi
where tags ? 'highway' and ( tags->'name' like '%;%' or tags->'name' like '%/%'));