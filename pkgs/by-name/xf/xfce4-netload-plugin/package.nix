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
  pname = "xfce4-netload-plugin";
  version = "1.5.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "panel-plugins";
    repo = "xfce4-netload-plugin";
    tag = "xfce4-netload-plugin-${finalAttrs.version}";
    hash = "sha256-R6RFjg9nGj14F37r/m8k7LkWlAOFvYp3fcaHhDFoqRY=";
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
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "xfce4-netload-plugin-"; };

  meta = {
    description = "Internet load speed plugin for Xfce4 panel";
    homepage = "https://gitlab.xfce.org/panel-plugins/xfce4-netload-plugin";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
