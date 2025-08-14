# osm-qa-db

osm-qa-db imports into a postgreSQL an OSM extracts from geofabrik for a country and runs multiple sql data integrity checkers. After the script is finished it will the outputs will be in `/outputs/country-name-timestamp` in geoJSON format. Current checkers are:
* links_with_problems - `highway links that have ref or name tag`
* missing_name - `highways that don't have a name tag`
* missing_ref - `highways that don't have a ref tag`
* motorway_without_oneway - `motorways that don't have an oneway tag`
* name_uppercase - `highways with name uppercase`
* roads_without_surface - `highways without surface tag`
* roundabout_with_oneway - `roundabouts that have oneway tag`
* wierd_names - `highways with weird characters`
* wrong_oneway_tag - `highways with oneway = -1 `

**dependecies:**
* osmosis
* postgreSQL16 + postgis
* ogr2ogr - `sudo apt install gdal-bin`
* java for osmosis - `sudo apt install default-jre`
* wsl 2 (ubuntu)

Run `main.sh` with paramenters to generate osm-qa-db output.<br>

Example command for a country:
`./main.sh -c romania -u armin -p armin` <br>
`-c` for country | `-u` for db username | `-p` for db password.

**NOTES:**

* `chmod u+x main.sh` before first run <br>
* `chmod u+x osmosis/bin/osmosis` before first run <br>
* osmosis must be added as environment variable
* You must have `CREATEDB` privileges with your postgreSQL role <br>
* in main.sh the import is hardcoded to `localhost:5434` - you can change it to your required hostname + port. Check what port is postgreSQL listening in `/etc/postgresql/16/main/postgresql.conf` <br>
* For WSL 2 users make sure to start postgresql service first `sudo service postgresql start`<br>
* osmosis must be added as environment variable
* the bigger the geofabrik osm extract and the bigger the import time / db size - `romania.osm.pbf` takes ~ 10 minutes to process on a `13700k` with `32 GB RAM` and `nvme SSD` in `WSL 2`