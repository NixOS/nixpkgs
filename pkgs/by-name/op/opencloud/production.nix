import ./generic.nix {
  version = "7.2.7";
  production = true;
  hash = "sha256-LsvIJsXei1OLWHr0mAoIzF8IWn2tAhcneqFbJXZAC0M=";
  webVersion = "7.1.8";
  webHash = "sha256-KCX1KMUFdujile3IItGYsVQu/GIW3y8/kN3uf43NNLk=";
  webPnpmDepsHash = "sha256-YEdZ5B11I6U140qam7e1TMOacRqUeINhr/TI13ddAa0=";
  idpWebPnpmDepsHash = "sha256-pQ01vBvC29B5oxDWtt7anI5QtFbvQFFBVamQtA2WTNo=";
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/op/opencloud/production.nix"
  ];
}
