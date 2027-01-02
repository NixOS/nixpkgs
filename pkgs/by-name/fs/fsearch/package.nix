{
  lib,
  stdenv,
  fetchFromGitHub,
  gtk3,
  pcre2,
  glib,
  desktop-file-utils,
  meson,
  ninja,
  pkg-config,
  wrapGAppsHook3,
  gettext,
  icu,
  itstool,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fsearch";
  version = "0.3.3";

  src = fetchFromGitHub {
    owner = "cboxdoerfer";
    repo = "fsearch";
    tag = finalAttrs.version;
    hash = "sha256-6rHreuXFw7YNiO9e6A5R5dfXoxag0XQfRgYPk5KBMpI=";
  };

  nativeBuildInputs = [
    desktop-file-utils
    meson
    ninja
    pkg-config
    wrapGAppsHook3
    gettext
    itstool
  ];

  buildInputs = [
    glib
    gtk3
    pcre2
    icu
  ];

  doCheck = true;

  meta = {
    description = "Fast file search utility for Unix-like systems based on GTK+3";
    homepage = "https://github.com/cboxdoerfer/fsearch.git";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ artturin ];
    platforms = lib.platforms.unix;
    mainProgram = "fsearch";
    broken = stdenv.hostPlatform.isDarwin; # never built on Hydra https://hydra.nixos.org/job/nixpkgs/trunk/fsearch.x86_64-darwin
  };
})
