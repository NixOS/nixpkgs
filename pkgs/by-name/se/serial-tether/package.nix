{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
let
  pname = "serial-tether";
  version = "0.11.0";
in
rustPlatform.buildRustPackage {
  inherit pname version;

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hulryung";
    repo = pname;
    tag = "v${version}";
    hash = "sha256-rSZxVZmZ7riuMgRd9Iwpei3cwQfe17bXoeGTzX4mjH8";
  };
  cargoHash = "sha256-g2rjbPrGLFFbn+K0SvTquwAXvTarOW2RVqyE7yLzk9E=";
  doCheck = false;
  meta = {
    description = "Daemon and CLI for sharing a single serial device between multiple clients";
    homepage = "https://hulryung.github.io/serial-tether/";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "tether";
    maintainers = with lib.maintainers; [ llamato ];
    platforms = with lib.platforms; linux ++ darwin;
  };
}
