{
  stdenv,
  lib,
  fetchFromGitLab,
  glib,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook3,
  xfce4-exo,
  gst_all_1,
  gtk3,
  libburn,
  libgudev,
  libisofs,
  libxfce4ui,
  libxfce4util,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xfburn";
  version = "0.8.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "apps";
    repo = "xfburn";
    tag = "xfburn-${finalAttrs.version}";
    hash = "sha256-XS/hQAP47I7JEpzI72IviytElD2ABVmgFLN8jtrTdMI=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    glib # glib-genmarshal
    meson
    ninja
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    xfce4-exo
    glib
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gtk3
    libburn
    libgudev
    libisofs
    libxfce4ui
    libxfce4util
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfburn-"; };

  meta = {
    description = "Disc burner and project creator for Xfce";
    homepage = "https://gitlab.xfce.org/apps/xfburn";
    license = lib.licenses.gpl2Plus;
    mainProgram = "xfburn";
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
