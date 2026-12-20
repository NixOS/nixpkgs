{ mkDprintRustPlugin, rustPackages_1_100 }:

mkDprintRustPlugin {
  pname = "dprint-plugin-mago";
  rustPlatform = rustPackages_1_100.rustPlatform;
  cargoBuildFlags = [
    "--features"
    "wasm"
  ];
}
