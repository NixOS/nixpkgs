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
  xfconf,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xfce4-cpugraph-plugin";
  version = "1.3.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "panel-plugins";
    repo = "xfce4-cpugraph-plugin";
    tag = "xfce4-cpugraph-plugin-${finalAttrs.version}";
    hash = "sha256-b81tnCgj9cIxU5eEm5Zo+pGe/aaSPnwuJ87V/Bq1fNQ=";
  };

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
    xfconf
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfce4-cpugraph-plugin-"; };

  meta = {
    description = "CPU graph show for Xfce panel";
    homepage = "https://gitlab.xfce.org/panel-plugins/xfce4-cpugraph-plugin";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
