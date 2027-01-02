{ radicle-node }:

radicle-node.override {
  version = "1.12.0";
  srcHash = "sha256-hImYypRo+H3b5yqyvXPjBbZarmafm/Qo8LxgbJvhcLc=";
  cargoHash = "sha256-mxzNhildfyht1r2arIm8g3AhB/BLHFS2F6htaFGuH9E=";
  updateScriptExtraArgs = [
    "--version=unstable"
    "--override-filename=pkgs/by-name/ra/radicle-node-unstable/package.nix"
  ];
}
