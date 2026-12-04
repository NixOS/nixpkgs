{
  lib,
  bign-handheld-thumbnailer,
  cargo,
  fetchFromGitHub,
  glib,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  rustPlatform,
  rustc,
  stdenv,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bign-handheld-thumbnailer";
  version = "2.0.0";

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

  strictDeps = true;

  nativeBuildInputs = [
    cargo
    meson
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
  ];

  buildInputs = [ glib ];

  mesonFlags = [
    "-Dupdate_mime_database=false"
  ];

  passthru = {
    tests.version = testers.testVersion {
      package = bign-handheld-thumbnailer;
      version = "v${finalAttrs.version}";
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Thumbnailer for Nintendo handheld systems (Nintendo DS and 3DS) roms and files";
    homepage = "https://github.com/MateusRodCosta/bign-handheld-thumbnailer";
    changelog = "https://github.com/MateusRodCosta/bign-handheld-thumbnailer/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ getchoo ];
    mainProgram = "bign-handheld-thumbnailer";
    # This is based on GIO
    inherit (glib.meta) platforms;
  };
})
