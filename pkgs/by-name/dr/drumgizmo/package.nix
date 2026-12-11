{
  lib,
  stdenv,
  fetchurl,
  fetchDebianPatch,
  alsa-lib,
  expat,
  gettext,
  glib,
  libjack2,
  libxext,
  libx11,
  libpng,
  libpthread-stubs,
  libsmf,
  libsndfile,
  lv2,
  pkg-config,
  zita-resampler,
}:

stdenv.mkDerivation rec {
  version = "0.9.20";
  pname = "drumgizmo";

  src = fetchurl {
    url = "https://www.drumgizmo.org/releases/${pname}-${version}/${pname}-${version}.tar.gz";
    sha256 = "sha256-AF8gQLiB29j963uI84TyNHIC0qwEWOCqmZIUWGq8V2o=";
  };

  patches = [
    (fetchDebianPatch {
      pname = "drumgizmo";
      version = "0.9.20";
      debianRevision = "3";
      patch = "0005-fix_ftbfs_with_gcc13.patch";
      hash = "sha256-y5NDZ+3t6GkBeF/5UY8dwtH8k0cuM+5SGBGPSV7AX7M=";
    })
    ./fix-non-ascii.patch
  ];

  configureFlags = [ "--enable-lv2" ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gettext
    pkg-config
  ];

  buildInputs = [
    alsa-lib
    expat
    glib
    libjack2
    libxext
    libx11
    libpng
    libpthread-stubs
    libsmf
    libsndfile
    lv2
    zita-resampler
  ];

  meta = {
    description = "LV2 sample based drum plugin";
    homepage = "https://www.drumgizmo.org";
    license = lib.licenses.lgpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.nico202 ];
  };
}
