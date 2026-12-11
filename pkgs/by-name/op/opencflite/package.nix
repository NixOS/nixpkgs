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

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    icu
    libkqueue
    libuuid
    tzdata
    zlib
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  configureFlags = [
    # Host icu-config; the pkg-config fallback asks for a nonexistent icu module and links no ICU
    "ac_cv_path_ICU_CONFIG=${lib.getExe' (lib.getDev icu) "icu-config"}"
  ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  enableParallelBuilding = true;

  meta = {
    description = "Cross platform port of the macOS CoreFoundation";
    homepage = "https://github.com/gerickson/opencflite";
    license = lib.licenses.apple-psl20;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = [ "x86_64-linux" ];
  };
})
