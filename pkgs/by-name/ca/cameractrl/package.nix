{
  lib,
  stdenv,
  fetchFromGitLab,
  wrapGAppsHook4,
  appstream,
  blueprint-compiler,
  desktop-file-utils,
  gettext,
  glib,
  gtk4,
  gtk4-layer-shell,
  libadwaita,
  libgudev,
  meson,
  ninja,
  pkg-config,
  vala,
  gitUpdater,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "cameractrl";
  version = "1.0";

  src = fetchFromGitLab {
    owner = "NekoCWD";
    repo = "cameractrl";
    tag = finalAttrs.version;
    hash = "sha256-a+r4zmTMbBrhAB3WRHHXk1iz4ER/DNvH7XeDxxXbryI=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    appstream
    blueprint-compiler
    desktop-file-utils
    gettext
    glib
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    gtk4-layer-shell
    libadwaita
    libgudev
  ];

  __structuredAttrs = true;

  passthru = {
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Manual focus control overlay for Phosh";
    homepage = "https://gitlab.com/NekoCWD/cameractrl";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "cameractrl";
  };
})
