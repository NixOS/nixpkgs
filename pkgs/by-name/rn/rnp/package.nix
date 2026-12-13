{
  lib,
  stdenv,
  asciidoctor,
  botan3,
  bzip2,
  cmake,
  fetchFromGitHub,
  gnupg,
  gtest,
  json_c,
  pkg-config,
  python3,
  sexpp,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rnp";
  version = "0.18.1";

  src = fetchFromGitHub {
    owner = "rnpgp";
    repo = "rnp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-GEgogKPMqBYYufCcjbaCmlNWtV/hxx3ZMfij+HAoHx8=";
  };

  buildInputs = [
    zlib
    bzip2
    json_c
    botan3
    sexpp
    gtest # Tests are always built
  ];

  patches = [
    # tracked at https://github.com/rnpgp/rnp/pull/2381
    ./0001-fix-build-with-Botan-3.11.patch
  ];

  cmakeFlags = [
    "-DCMAKE_INSTALL_PREFIX=${placeholder "out"}"
    "-DBUILD_SHARED_LIBS=on"
    "-DBUILD_TESTING=on"
    "-DDOWNLOAD_GTEST=off"
    "-DDOWNLOAD_RUBYRNP=off"
    "-DSYSTEM_LIBSEXPP=on"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    asciidoctor
    cmake
    gnupg
    pkg-config
    python3
  ];

  # NOTE: check-only inputs should ideally be moved to nativeCheckInputs, but it
  # would fail during buildPhase.
  # nativeCheckInputs = [ gtest python3 ];

  outputs = [
    "out"
    "lib"
    "dev"
  ];

  preConfigure = ''
    echo "v${finalAttrs.version}" > version.txt
  '';

  meta = {
    homepage = "https://github.com/rnpgp/rnp";
    description = "High performance C++ OpenPGP library, fully compliant to RFC 4880";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ ribose-jeffreylau ];
  };
})
