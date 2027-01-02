# Creating the test data
First, write two OSM data files, `v4.osm` and `v5.osm`. `v4.osm` will be used to initialize the database, and `v5.osm` will be used to test its ability to apply diffs. Then run the following commands:
```
osmium cat v4.osm \
  --output-header=replicationTimestamp=2026-12-02T12:00:00Z \
  --output-header=replicationSequenceNumber=4 \
  --output-header=replicationBaseUrl=http://extract_server/updates/ \
  -o test.osm.pbf
osmium cat v4.osm -o 004.osc.gz
osmium derive-changes v4.osm v5.osm -o 005.osc.gz
```

