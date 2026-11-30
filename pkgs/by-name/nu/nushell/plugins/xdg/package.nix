{
  stdenv,
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nu_plugin_xdg";
  version = "0.1.0-unstable-2026-11-09";

  src = fetchFromGitHub {
    owner = "manic-systems";
    repo = "xdg-utils.nu";
    rev = "e4541a6ac913bd271e4af643864b66ab9792a906";
    hash = "sha256-bn0+cdlefJhWJR0jNPJIM2dNhpPiX7SRsMuwqzegpEA=";
  };

  sourceRoot = "${finalAttrs.src.name}/plugins";

  cargoPatches = [ ./bump-nu-0.117.patch ];

  cargoHash = "sha256-XI1qHyK3NqYsNljkBspWzjchJNP5kgTAeijOPidpQjY=";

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
