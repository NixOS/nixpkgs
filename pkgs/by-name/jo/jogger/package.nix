{
  lib,
  stdenv,
  fetchFromCodeberg,
  rustPlatform,
  meson,
  ninja,
  pkg-config,
  cargo,
  rustc,
  blueprint-compiler,
  wrapGAppsHook4,
  desktop-file-utils,
  libadwaita,
  libshumate,
  alsa-lib,
  espeak,
  sqlite,
  glib-networking,
  libsoup_3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "jogger";
  version = "2.3.0";

  src = fetchFromCodeberg {
    owner = "baarkerlounger";
    repo = "jogger";
    tag = finalAttrs.version;
    hash = "sha256-Fos37S+DvefTxIWxcfQgUqPtgB+YFbpMoNtBXSfojPM=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-5QUCPGdmFICBd5h8GRaCllkJ8XlpcvJOi4kskthfiC4=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustPlatform.bindgenHook
    cargo
    rustc
    blueprint-compiler
    wrapGAppsHook4
    desktop-file-utils
  ];

  buildInputs = [
    libadwaita
    libshumate
    alsa-lib
    espeak
    sqlite
    glib-networking
    libsoup_3
  ];

  meta = {
    description = "App for Gnome Mobile to Track running and other workouts";
    homepage = "https://codeberg.org/baarkerlounger/jogger";
    license = with lib.licenses; [
      gpl3Plus
      cc0
    ];
    mainProgram = "jogger";
    maintainers = with lib.maintainers; [ aleksana ];
    platforms = lib.platforms.linux;
  };
})
