{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  icu,
  libkqueue,
  libuuid,
  tzdata,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "opencflite";
  version = "635.21.8";

  src = fetchFromGitHub {
    owner = "gerickson";
    repo = "opencflite";
    rev = "opencflite-${finalAttrs.version}";
    hash = "sha256-ijyj4SFYQ0wZAFM2ehNnR9+yu5yDTSVW3VBycBT9l+A=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    icu
    libkqueue
    libuuid
    tzdata
    zlib
  ];

  configureFlags = [
    # Host icu-config; the pkg-config fallback asks for a nonexistent icu module and links no ICU
    "ac_cv_path_ICU_CONFIG=${lib.getExe' (lib.getDev icu) "icu-config"}"
  ];

  enableParallelBuilding = true;

  meta = {
    description = "Cross platform port of the macOS CoreFoundation";
    homepage = "https://github.com/gerickson/opencflite";
    license = lib.licenses.apple-psl20;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = [ "x86_64-linux" ];
  };
})
