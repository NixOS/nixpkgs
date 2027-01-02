{
  stdenv,
  lib,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook3,
  gtk3,
  glib,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gigolo";
  version = "0.6.1";

  src = fetchFromGitLab {
    domain = "gitlab.xfce.org";
    owner = "apps";
    repo = "gigolo";
    tag = "gigolo-${finalAttrs.version}";
    hash = "sha256-yCJAMkeJb/NO7zAqMvNlmYpYxkMB67clFk+vj6OYn6g=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    glib # glib-compile-resources
    meson
    ninja
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    glib
  ];

  passthru.updateScript = gitUpdater { rev-prefix = "gigolo-"; };

  meta = {
    description = "Frontend to easily manage connections to remote filesystems";
    homepage = "https://gitlab.xfce.org/apps/gigolo";
    license = lib.licenses.gpl2Plus;
    mainProgram = "gigolo";
    teams = [ lib.teams.xfce ];
    platforms = lib.platforms.linux;
  };
})
