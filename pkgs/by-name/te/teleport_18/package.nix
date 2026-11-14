{
  buildTeleport,
  buildGo126Module,
  wasm-bindgen-cli_0_2_122,
  withRdpClient ? true,
  extPatches ? [ ],
}:

buildTeleport {
  version = "18.11.10";
  hash = "sha256-FNRICnGsmNrDoVUnRlpF+ccm81v/gYzpPaOGP2WnPDM=";
  vendorHash = "sha256-ZAhKa9ipbWZGDBKsqWuK42bFBJucP82mXYahIO+bz4I=";
  pnpmHash = "sha256-Mk49jHFKGTZIjRkXIPD78Fym081A23lVDsnSQbtktEQ=";
  cargoHash = "sha256-LDcGziWtPAw5arqoVV3NWnt++7OpZBa9NGKhvWAaf4s=";

  wasm-bindgen-cli = wasm-bindgen-cli_0_2_122;
  # Go is pinned for github.com/charlievieth/strcase, which panics at
  # startup unless its Unicode tables exactly match the Go compiler's
  # unicode.Version:
  #   panic: strcase.UnicodeVersion "15.0.0" != unicode.Version "17.0.0"
  buildGoModule = buildGo126Module; # upgrade manually; do not unpin
  inherit withRdpClient extPatches;
}
