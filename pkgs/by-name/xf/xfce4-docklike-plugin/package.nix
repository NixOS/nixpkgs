{
  stdenv,
  lib,
  fetchFromGitLab,
  gettext,
  meson,
  ninja,
  pkg-config,
  cairo,
  glib,
  gtk3,
  gtk-layer-shell,
  libx11,
  libxi,
  libxfce4ui,
  libxfce4util,
  libxfce4windowing,
  xfce4-panel,
  xfconf,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xfce4-docklike-plugin";
  version = "0.5.2";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "panel-plugins";
    repo = "xfce4-docklike-plugin";
    tag = "xfce4-docklike-plugin-${finalAttrs.version}";
    hash = "sha256-bdi7WEXQHsxbwcpHzM5HdKopUV8hUyPSrc2NjRiO0T8=";
  };

  strictDeps = true;

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    gettext
    glib # glib-compile-resources
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    cairo
    glib
    gtk3
    gtk-layer-shell
    libx11
    libxi
    libxfce4ui
    libxfce4util
    libxfce4windowing
    xfce4-panel
    xfconf
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfce4-docklike-plugin-"; };

  meta = {
    homepage = "https://docs.xfce.org/panel-plugins/xfce4-docklike-plugin/start";
    description = "Modern, minimalist taskbar for Xfce";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
