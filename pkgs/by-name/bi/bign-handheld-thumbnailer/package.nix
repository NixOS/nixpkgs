{
  lib,
  stdenv,
  fetchFromGitHub,
  cargo,
  meson,
  ninja,
  nix-update-script,
  rustPlatform,
  rustc,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bign-handheld-thumbnailer";
  version = "2.0.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MateusRodCosta";
    repo = "bign-handheld-thumbnailer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dt4DBGpwGcpfOl6X1BrUhe+mQ/XKICNoIXuvlM9yWuc=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-w4JUXxSb6EGEUy/N7r6ae4l7uYEnKfJnNQFXQcIJUe4=";
  };

  nativeBuildInputs = [
    cargo
    meson
    ninja
    rustPlatform.cargoSetupHook
    rustc
  ];

  mesonFlags = [
    (lib.mesonBool "generate_metainfo" true)
    (lib.mesonBool "update_mime_database" false)
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Thumbnailer for Nintendo handheld game consoles (DS and 3DS) roms and homebrew";
    homepage = "https://github.com/MateusRodCosta/bign-handheld-thumbnailer";
    changelog = "https://github.com/MateusRodCosta/bign-handheld-thumbnailer/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ getchoo ];
    platforms = lib.platforms.unix;
    mainProgram = "bign-handheld-thumbnailer";
  };
})
