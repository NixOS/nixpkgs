{
  stdenv,
  lib,
  rustPlatform,
  xdg-utils-nu,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nu_plugin_xdg";
  inherit (xdg-utils-nu)
    version
    src
    cargoDeps
    ;

  sourceRoot = "${finalAttrs.src.name}/plugins";

  cargoBuildFlags = [
    "-p"
    "nu_plugin_xdg"
  ];
  cargoTestFlags = [
    "-p"
    "nu_plugin_xdg"
    "-p"
    "xdg-core"
  ];

  nativeBuildInputs = lib.optionals stdenv.cc.isClang [ rustPlatform.bindgenHook ];

  meta = {
    description = "Nushell plugin for XDG Desktop";
    mainProgram = "nu_plugin_xdg";
    homepage = "https://github.com/manic-systems/xdg-utils.nu";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ qweered ];
    platforms = lib.platforms.linux;
  };
})
