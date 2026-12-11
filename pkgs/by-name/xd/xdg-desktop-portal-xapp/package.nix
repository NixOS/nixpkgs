{
  stdenv,
  lib,
  fetchFromGitHub,
  gettext,
  meson,
  ninja,
  pkg-config,
  wrapGAppsNoGuiHook,
  cinnamon-desktop,
  glib,
  gtk3,
  gsettings-desktop-schemas,
  mate-desktop,
  xapp,
  xdg-desktop-portal,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xdg-desktop-portal-xapp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.3";
=======
<<<<<<< HEAD
  version = "1.2.3";
=======
  version = "1.2.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.4";
=======
  version = "1.2.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "xdg-desktop-portal-xapp";
    rev = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-XknrK1k619FCmOZYJuaThtRTdl9dyw6Yh7ZKid+rg3Y=";
=======
<<<<<<< HEAD
    hash = "sha256-XknrK1k619FCmOZYJuaThtRTdl9dyw6Yh7ZKid+rg3Y=";
=======
    hash = "sha256-iqKvQ+O5WAmPUP5hVCqJW3+GHIEMzVTDD2gR24GMbbk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-iqKvQ+O5WAmPUP5hVCqJW3+GHIEMzVTDD2gR24GMbbk=";
=======
    hash = "sha256-XknrK1k619FCmOZYJuaThtRTdl9dyw6Yh7ZKid+rg3Y=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    gettext
    meson
    ninja
    pkg-config
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    cinnamon-desktop # org.cinnamon.desktop.background
    glib
    gtk3
    gsettings-desktop-schemas # org.gnome.system.location
    mate-desktop # org.mate.background
    xapp # org.x.apps.portal
    xdg-desktop-portal
  ];

  mesonFlags = [
    "-Dsystemduserunitdir=${placeholder "out"}/lib/systemd/user"
  ];

  preFixup = ''
    # For xfce4-set-wallpaper
    gappsWrapperArgs+=(--prefix PATH : "${lib.makeBinPath [ xapp ]}")
  '';

  meta = {
    description = "Backend implementation for xdg-desktop-portal for Cinnamon, MATE, Xfce";
    homepage = "https://github.com/linuxmint/xdg-desktop-portal-xapp";
    teams = [ lib.teams.cinnamon ];
    platforms = lib.platforms.linux;
    license = lib.licenses.lgpl21Plus;
  };
})
