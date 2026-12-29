{ radicle-node }:

radicle-node.override {
  version = "1.12.0-rc.4";
  srcHash = "sha256-Ua8RiIAoUGBjGPp1mzxLG5tXg2oqO5K/s3HPoApXKdk=";
  cargoHash = "sha256-mxzNhildfyht1r2arIm8g3AhB/BLHFS2F6htaFGuH9E=";
  updateScriptExtraArgs = [
    "--version=unstable"
    "--override-filename=pkgs/by-name/ra/radicle-node-unstable/package.nix"
  ];
}
