import ./generic.nix {
  version = "9.2.0";
  production = false;
  hash = "sha256-teSXFj5GVVEE657iP0uQEe/aUXtwoaCNRsLWd9KhcTI=";
  webVersion = "8.3.0";
  webHash = "sha256-YXxpzoOxaCjqpthcwrji2jlgzQJ4lDd7IZQS36nN6Po=";
  webPnpmDepsHash = "sha256-BAZaU5yLFID96oMm4h92nox/FDP/d/tqdoSNT3DBOj8=";
  idpWebPnpmDepsHash = "sha256-k6CzXQuUMXWiUnviljRx1u1ApmORRZhdlUQBlgMh02I=";
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/op/opencloud/package.nix"
  ];
}
