import ./generic.nix {
  version = "17.0.3";
  hash = "sha256-G5mom6auVdi5iBV0AWiPHJBUhqa3fmGMBrtkTMU7fz0=";
  npmDepsHash = "sha256-DpKuQ+jVijX0BdldFjkS+8nseJ5DXR4xw+PHGBwHKLQ=";
  vendorHash = "sha256-HRjGncX8oOLqF4+fohgfDx8NPjtW9YzBFsL0JbEfG/E=";
  lts = false;
  nixUpdateExtraArgs = [
    "--override-filename"
    "pkgs/by-name/fo/forgejo/package.nix"
  ];
}
