{
  stdenv,
  lib,
  rustPlatform,
  pkg-config,
  xdg-utils-nu,
  dbus,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nu_plugin_dbus";
  inherit (xdg-utils-nu)
    version
    src
    cargoDeps
    ;

  sourceRoot = "${finalAttrs.src.name}/plugins";

  cargoBuildFlags = [
    "-p"
    "nu_plugin_dbus"
  ];
  cargoTestFlags = [
    "-p"
    "nu_plugin_dbus"
  ];

  nativeBuildInputs = [ pkg-config ] ++ lib.optionals stdenv.cc.isClang [ rustPlatform.bindgenHook ];
  buildInputs = [ dbus ];

  meta = {
    description = "Nushell plugin for communicating with D-Bus";
    mainProgram = "nu_plugin_dbus";
    homepage = "https://github.com/manic-systems/xdg-utils.nu";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      aftix
      qweered
    ];
    platforms = lib.platforms.linux;
  };
})
