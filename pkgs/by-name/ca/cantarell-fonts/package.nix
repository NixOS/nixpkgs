{
  stdenv,
  lib,
  fetchFromGitLab,
  meson,
  ninja,
  python3Packages,
  gettext,
  gitUpdater,
}:

stdenv.mkDerivation rec {
  pname = "cantarell-fonts";
  version = "0.311";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    owner = "GNOME";
    repo = "cantarell-fonts";
    tag = version;
    hash = "sha256-FR53OZxJ7WRUDqMB2GriQ3UOxozWwbFiz3/9VaUWYrc=";
  };

  nativeBuildInputs = [
    meson
    ninja
    python3Packages.afdko # for otfautohint
    python3Packages.cffsubr
    python3Packages.ufo2ft
    python3Packages.ufolib2
    python3Packages.uharfbuzz
    gettext
  ];

  passthru = {
    updateScript = gitUpdater { };
  };

  meta = {
    changelog = "https://gitlab.gnome.org/GNOME/cantarell-fonts/-/blob/${src.tag}/NEWS";
    description = "Default typeface used in the user interface of GNOME since version 3.0";
    homepage = "https://cantarell.gnome.org/";
    platforms = lib.platforms.all;
    license = lib.licenses.ofl;
    maintainers = [ ];
  };
}
