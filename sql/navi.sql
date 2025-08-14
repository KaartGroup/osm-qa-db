create table navi as(
select * from ways where
tags->'highway'='primary'
or tags->'highway'='secondary'
or tags->'highway'='tertiary'
or tags->'highway'='residential'
or tags->'highway'='motorway'
or tags->'highway'='trunk'
or tags->'highway'='service'
or tags->'highway'='primary_link'
or tags->'highway'='secondary_link'
or tags->'highway'='tertiary_link'
or tags->'highway'='motorway_link'
or tags->'highway'='trunk_link'
);