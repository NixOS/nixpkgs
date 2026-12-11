{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  meson,
  ninja,
  pkg-config,
  vala,
  wrapGAppsHook4,
  accountsservice,
  glib,
  granite7,
  gsettings-desktop-schemas,
  gtk4,
  pantheon-wayland,
  systemdLibs,
  libadwaita,
  libx11,
}:

<<<<<<< HEAD
<<<<<<< HEAD
stdenv.mkDerivation {
  pname = "xdg-desktop-portal-pantheon";
  version = "8.2.0-unstable-2026-06-04";
=======
<<<<<<< HEAD
stdenv.mkDerivation {
  pname = "xdg-desktop-portal-pantheon";
  version = "8.2.0-unstable-2026-06-04";
=======
stdenv.mkDerivation (finalAttrs: {
  pname = "xdg-desktop-portal-pantheon";
  version = "8.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
stdenv.mkDerivation (finalAttrs: {
  pname = "xdg-desktop-portal-pantheon";
  version = "8.3.0";
=======
stdenv.mkDerivation {
  pname = "xdg-desktop-portal-pantheon";
  version = "8.2.0-unstable-2026-06-04";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "elementary";
    repo = "portals";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "c5f6fa1179bfa51429ddf4b2d268c7f2295dfff8";
    hash = "sha256-gHWvY205Jy69LpNtqCr+prtalf7bSVZ971sGbhMuqnA=";
=======
<<<<<<< HEAD
    rev = "c5f6fa1179bfa51429ddf4b2d268c7f2295dfff8";
    hash = "sha256-gHWvY205Jy69LpNtqCr+prtalf7bSVZ971sGbhMuqnA=";
=======
    tag = finalAttrs.version;
    hash = "sha256-V6Y2pFZ6fFU4NAqj8xEP7tw9MhjWycjMx/6rLTPQGbk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = finalAttrs.version;
    hash = "sha256-V6Y2pFZ6fFU4NAqj8xEP7tw9MhjWycjMx/6rLTPQGbk=";
=======
    rev = "c5f6fa1179bfa51429ddf4b2d268c7f2295dfff8";
    hash = "sha256-gHWvY205Jy69LpNtqCr+prtalf7bSVZ971sGbhMuqnA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  buildInputs = [
    accountsservice
    glib
    granite7
    gsettings-desktop-schemas
    gtk4
    pantheon-wayland
    systemdLibs
    libadwaita
    libx11
  ];

  mesonFlags = [
    "-Dsystemduserunitdir=${placeholder "out"}/lib/systemd/user"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Backend implementation for xdg-desktop-portal for the Pantheon desktop environment";
    homepage = "https://github.com/elementary/portals";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.pantheon ];
  };
<<<<<<< HEAD
<<<<<<< HEAD
}
=======
<<<<<<< HEAD
}
=======
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
})
=======
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
