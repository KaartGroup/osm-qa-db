#!/bin/sh
#argument looper
while getopts c:u:p: flag
do
    case "${flag}" in
        c) dbname=${OPTARG};;
        u) dbuser=${OPTARG};;
        p) dbpass=${OPTARG};;
    esac
done
echo "db-name: $country";
echo "postgres username: $user";
echo "pass: $pass";
echo "Welcome to the osm-qa-db script."
export PGPASSWORD="$dbpass"
echo "--------"
#remove previous db and outputs
dropdb $dbname --force
rm -rf output/*.geojson
rm -rf input_file/*.osm.pbf
#downloading country export from geofabrik
wget -nc -P input_file/ http://download.geofabrik.de/africa/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/antartica/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/asia/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/australia-oceania/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/central-america/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/europe/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/north-america/$dbname-latest.osm.pbf
wget -nc -P input_file/ http://download.geofabrik.de/south-america/$dbname-latest.osm.pbf
#create db
createdb $dbname
psql $dbname -f sql/create_extension.sql
psql $dbname -f osmosis/bin/pgsnapshot_schema_0.6.sql 
psql $dbname -f osmosis/bin/pgsnapshot_schema_0.6_linestring.sql
echo "Database is ready for import."
#import using osmosis
#NOTE your host could have a different port - default is 5432 - I am using 5434 because postgreSQL is installed on WSL2
osmosis -v --rbf input_file/$dbname-latest.osm.pbf --wp host=localhost:5434 database=$dbname user=$dbuser password=$dbpass
#run .sql checkers
psql $dbname -f sql/navi.sql 
psql $dbname -f sql/create_index_highway.sql
psql $dbname -f sql/links_with_problems.sql 
psql $dbname -f sql/missing_name.sql 
psql $dbname -f sql/missing_ref.sql 
psql $dbname -f sql/motorway_without_oneway.sql 
psql $dbname -f sql/roads_without_surface.sql 
psql $dbname -f sql/wierd_names.sql 
psql $dbname -f sql/wrong_oneway_tag.sql
psql $dbname -f sql/name_uppercase.sql
#create folder for output if it does not exist
mkdir -p output
#export in output/
pgsql2shp -f output/links_with_problems.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname links_with_problems 
pgsql2shp -f output/missing_name.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname missing_name
pgsql2shp -f output/missing_ref.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname missing_ref
pgsql2shp -f output/motorway_without_oneway.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname motorway_without_oneway
pgsql2shp -f output/roads_without_surface.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname roads_without_surface
pgsql2shp -f output/wierd_names.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname wierd_names
pgsql2shp -f output/wrong_oneway_tag.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname wrong_oneway_tag
pgsql2shp -f output/name_uppercase.shp -h localhost -p 5434 -u $dbuser -P $dbpass $dbname name_uppercase
#convert to geoJSON
ogr2ogr -f GeoJSON output/links_with_problems.geojson output/links_with_problems.shp
ogr2ogr -f GeoJSON output/missing_name.geojson output/missing_name.shp
ogr2ogr -f GeoJSON output/missing_ref.geojson output/missing_ref.shp
ogr2ogr -f GeoJSON output/motorway_without_oneway.geojson output/motorway_without_oneway.shp
ogr2ogr -f GeoJSON output/roads_without_surface.geojson output/roads_without_surface.shp
ogr2ogr -f GeoJSON output/wierd_names.geojson output/wierd_names.shp
ogr2ogr -f GeoJSON output/wrong_oneway_tag.geojson output/wrong_oneway_tag.shp
ogr2ogr -f GeoJSON output/name_uppercase.geojson output/name_uppercase.shp
#clean shapefiles
rm -rf output/*.dbf
rm -rf output/*.prj 
rm -rf output/*.spx 
rm -rf output/*.cpg 
rm -rf output/*.shp 
rm -rf output/*.shx 
#move output to a folder with db-name
now=$dbname-$(date +%Y%m%d_%H%M%S)
date=$(date +%d/%m/%Y)
name="${now}_links_with_problems #Kaart 2024 #MR"
mkdir -p output/$now
mv output/*.geojson output/$now/
echo "osm-qa-db script finished succesfully check output/$dbname for output. "