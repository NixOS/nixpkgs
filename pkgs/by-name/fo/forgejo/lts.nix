import ./generic.nix {
  version = "15.0.14";
  hash = "sha256-uq7YQgALk6fMHlUDiMralq/fpfryRhxO+dsyMMslEfs=";
  npmDepsHash = "sha256-WEEIcmv844ekkBvoEgKqEtbo310H151nWzzsuu1XT/Q=";
  vendorHash = "sha256-gJjun9mobdxFGSutuDD9sPPvtIG3OiAmCkltMC2QPWY=";
  lts = true;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/lts.nix"
  ];
}
