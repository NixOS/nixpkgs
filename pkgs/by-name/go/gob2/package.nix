{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  glib,
  bison,
  flex,
  gnome,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gob2";
  version = "2.0.20";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "mirror://gnome/sources/gob2/${lib.versions.majorMinor finalAttrs.version}/gob2-${finalAttrs.version}.tar.xz";
    hash = "sha256-X+XXmQ/WWw1LYXuolECOuqbfRT8ngcFaHP3ylWwMVCg=";
  };

  # configure script looks for d-bus but it is only needed for tests
  nativeBuildInputs = [
    pkg-config
    bison
    flex
  ];
  buildInputs = [
    glib
  ];

  passthru = {
    updateScript = gnome.updateScript {
      packageName = finalAttrs.pname;
      versionPolicy = "none";
    };
  };

  meta = {
    description = "Preprocessor for making GObjects with inline C code";
    mainProgram = "gob2";
    homepage = "https://www.jirka.org/gob.html";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
