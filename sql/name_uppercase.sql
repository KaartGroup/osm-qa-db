create table cazuri as
select *, tags->'name'as name
from ways where (tags ? 'highway') and (tags->'name' is not null);

create table name_uppercase as  
(select id, name, tags->'highway' as highway,linestring
from cazuri where upper(name) = name);