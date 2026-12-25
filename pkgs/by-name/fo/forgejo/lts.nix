import ./generic.nix {
  version = "15.0.15";
  hash = "sha256-LqIFpIjHil5qrglDiIVwnsMCBkNTNU0CqlMtY3GXFWM=";
  npmDepsHash = "sha256-WEEIcmv844ekkBvoEgKqEtbo310H151nWzzsuu1XT/Q=";
  vendorHash = "sha256-gJjun9mobdxFGSutuDD9sPPvtIG3OiAmCkltMC2QPWY=";
  lts = true;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/lts.nix"
  ];
}
