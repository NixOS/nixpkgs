import ./generic.nix {
  version = "15.0.13";
  hash = "sha256-RGUetq1pFH56LVjHT4F5gzDNAX7T4IPUea7zKi3fEKI=";
  npmDepsHash = "sha256-WEEIcmv844ekkBvoEgKqEtbo310H151nWzzsuu1XT/Q=";
  vendorHash = "sha256-XRIv7DUvqpDnLLEobMxbNIEKDMZdd74QQATK1hJtyeM=";
  lts = true;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/lts.nix"
  ];
}
