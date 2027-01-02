{
  lib,
  stdenv,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  gettext,
  wrapGAppsHook4,
  desktop-file-utils,
  appstream-glib,
  glib,
  gtk4,
  libadwaita,
  gmobile,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-tour";
  version = "0.59.0";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    group = "World";
    owner = "Phosh";
    repo = "phosh-tour";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RIRyDfK0ieiyt9GNoATfjNBCqTXnttYleioQ5tHYb4Y=";
  };

  __structuredAttrs = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    gettext
    wrapGAppsHook4
    desktop-file-utils
    appstream-glib
  ];

  buildInputs = [
    glib
    gtk4
    libadwaita
    gmobile
  ];

  strictDeps = true;

  meta = {
    description = "Greeter style first-time user tutorial for Phosh";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh-tour";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ phodina ];
    platforms = lib.platforms.linux;
    mainProgram = "phosh-tour";
  };
})
