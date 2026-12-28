import ./generic.nix {
  version = "17.0.5";
  hash = "sha256-tl0CDBu7p/Ndjc7LrG38OTzF9ZZL/vLapU+MQNmC8o0=";
  npmDepsHash = "sha256-DpKuQ+jVijX0BdldFjkS+8nseJ5DXR4xw+PHGBwHKLQ=";
  vendorHash = "sha256-ijZs27g3zv1ND1dcxhEzAZSoZWcOP0OTI7lvqhRNrwA=";
  lts = false;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/package.nix"
  ];
}
