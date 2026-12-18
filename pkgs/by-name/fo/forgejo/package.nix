import ./generic.nix {
  version = "17.0.4";
  hash = "sha256-VXA++imP5V3GT8isF+8JnISPUO4DGpGLcLUePZNn1yY=";
  npmDepsHash = "sha256-DpKuQ+jVijX0BdldFjkS+8nseJ5DXR4xw+PHGBwHKLQ=";
  vendorHash = "sha256-ijZs27g3zv1ND1dcxhEzAZSoZWcOP0OTI7lvqhRNrwA=";
  lts = false;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/package.nix"
  ];
}
