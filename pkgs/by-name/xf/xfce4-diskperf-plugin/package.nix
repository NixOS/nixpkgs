{
  stdenv,
  lib,
  fetchFromGitLab,
  gettext,
  meson,
  ninja,
  pkg-config,
  glib,
  gtk3,
  libxfce4ui,
  libxfce4util,
  xfce4-panel,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xfce4-diskperf-plugin";
  version = "2.8.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "panel-plugins";
    repo = "xfce4-diskperf-plugin";
    tag = "xfce4-diskperf-plugin-${finalAttrs.version}";
    hash = "sha256-UtZI4fuDMPSJLVWMGqa0i2sxvgtlhz8OwLJ+12zejVs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    gettext
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    glib
    gtk3
    libxfce4ui
    libxfce4util
    xfce4-panel
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfce4-diskperf-plugin-"; };

  meta = {
    description = "Internet load speed plugin for Xfce4 panel";
    homepage = "https://gitlab.xfce.org/panel-plugins/xfce4-diskperf-plugin";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
