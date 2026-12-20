{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "tile38";
  version = "1.39.0";

  src = fetchFromGitHub {
    owner = "tidwall";
    repo = "tile38";
    tag = finalAttrs.version;
    hash = "sha256-DdhaepmlMbPMgXHrkd+dGxp7jLv27xqy1PnU1EeucTo=";
  };

  vendorHash = "sha256-KRfRWkoIJQR8bgHCbmTgkTs+TpPNVG4Ea6QZ9kqbLzA=";

  subPackages = [
    "cmd/tile38-cli"
    "cmd/tile38-server"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/tidwall/tile38/core.Version=${finalAttrs.version}"
  ];

  meta = {
    description = "Real-time Geospatial and Geofencing";
    longDescription = ''
      Tile38 is an in-memory geolocation data store, spatial index, and realtime geofence.
      It supports a variety of object types including lat/lon points, bounding boxes, XYZ tiles, Geohashes, and GeoJSON.
    '';
    homepage = "https://tile38.com/";
    license = lib.licenses.mit;
    teams = [ lib.teams.geospatial ];
  };
})
