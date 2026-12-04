import ./generic.nix {
  version = "7.2.6";
  production = true;
  hash = "sha256-2Y0+v4tFKjpiixv+LP7mhskZ9XP44s3k/shsfvk3fLc=";
  webVersion = "7.1.7";
  webHash = "sha256-GrsurGxOuw5XspqzSF2oexFi3pgemMEGIcpXoCap2no=";
  webPnpmDepsHash = "sha256-YEdZ5B11I6U140qam7e1TMOacRqUeINhr/TI13ddAa0=";
  idpWebPnpmDepsHash = "sha256-pQ01vBvC29B5oxDWtt7anI5QtFbvQFFBVamQtA2WTNo=";
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/op/opencloud/production.nix"
  ];
}
