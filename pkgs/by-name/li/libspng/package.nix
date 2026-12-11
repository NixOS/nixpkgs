{
  lib,
  fetchFromGitHub,
  stdenv,
  zlib,
  ninja,
  meson,
  pkg-config,
  cmake,
  libpng,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libspng";
  version = "0.7.4";

  src = fetchFromGitHub {
    owner = "randy408";
    repo = "libspng";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-BiRuPQEKVJYYgfUsglIuxrBoJBFiQ0ygQmAFrVvCz4Q=";
  };

  # disable two tests broken after libpng update
  # https://github.com/randy408/libspng/issues/276
  postPatch = ''
    cat tests/images/meson.build | grep -v "'ch1n3p04'" | grep -v "'ch2n3p08'" > tests/images/meson.build-patched
    mv tests/images/meson.build-patched tests/images/meson.build
  '';

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  mesonBuildType = "release";

  mesonFlags = [
    # this is required to enable testing
    # https://github.com/randy408/libspng/blob/bc383951e9a6e04dbc0766f6737e873e0eedb40b/tests/README.md#testing
    "-Ddev_build=true"
  ];

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;

  nativeCheckInputs = [
    cmake
  ];

  buildInputs = [
    zlib
    libpng
  ];

  nativeBuildInputs = [
    ninja
    meson
    pkg-config
  ];

  meta = {
    description = "Simple, modern libpng alternative";
    homepage = "https://libspng.org/";
    license = lib.licenses.bsd2;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ humancalico ];
=======
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ humancalico ];
=======
    maintainers = with lib.maintainers; [ akshatagarwl ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = with lib.maintainers; [ akshatagarwl ];
=======
    maintainers = with lib.maintainers; [ humancalico ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    platforms = lib.platforms.all;
  };
})
