{
  lib,
  stdenv,
  fetchFromGitLab,
  appstream-glib,
  callaudiod,
  desktop-file-utils,
  evolution-data-server-gtk4,
  gettext,
  glib,
  gst_all_1,
  gtk4,
  libadwaita,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  wrapGAppsHook4,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "vvmplayer";
  version = "2.6";

  src = fetchFromGitLab {
    owner = "kop316";
    repo = "vvmplayer";
    tag = finalAttrs.version;
    hash = "sha256-eSEXemihUDd3I3uxtIyfZJ5S5j9dXdv7w/D65TmNs6g=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    appstream-glib
    desktop-file-utils
    gettext
    gtk4
    meson
    ninja
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    callaudiod
    evolution-data-server-gtk4
    glib
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    libadwaita
  ];

  patches = [
    ./eds3.60.patch
  ];

  __structuredAttrs = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Visual Voicemail Player";
    homepage = "https://gitlab.com/kop316/vvmplayer";
    mainProgram = "vvmplayer";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
