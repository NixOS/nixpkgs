{
  stdenv,
  lib,
  fetchFromGitLab,
  gettext,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook3,
  glib,
  gtk3,
  libxfce4ui,
  libxfce4util,
  xfconf,
  libwnck,
  libx11,
  libxmu,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xfce4-taskmanager";
  version = "1.6.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "apps";
    repo = "xfce4-taskmanager";
    tag = "xfce4-taskmanager-${finalAttrs.version}";
    hash = "sha256-baOmeFQebVBHxFxvYWc+nWyz7epvLWA/H9EGyLMjw4k=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    gettext
    glib # glib-compile-resources
    meson
    ninja
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    gtk3
    libxfce4ui
    libxfce4util
    xfconf
    libwnck
    libx11
    libxmu
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfce4-taskmanager-"; };

  meta = {
    description = "Easy to use task manager for Xfce";
    homepage = "https://gitlab.xfce.org/apps/xfce4-taskmanager";
    license = lib.licenses.gpl2Plus;
    mainProgram = "xfce4-taskmanager";
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
