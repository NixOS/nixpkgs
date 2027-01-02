{
  brotli,
  cmake,
  pkg-config,
  fetchFromGitHub,
  lib,
  stdenv,
  static ? stdenv.hostPlatform.isStatic,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "woff2";
  version = "1.0.3";

  src = fetchFromGitHub {
    owner = "google";
    repo = "woff2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-N8A/Y56BlD7LIiEUdsnSSI0rm760J54XkmlH+Lk82aE=";
  };

  outputs = [
    "out"
    "dev"
    "lib"
  ];

  # Need to explicitly link to brotlicommon
  patches = lib.optional static ./brotli-static.patch;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  strictDeps = true;

  cmakeFlags = [
    "-DCANONICAL_PREFIXES=ON"
    "-DBUILD_SHARED_LIBS=${if static then "OFF" else "ON"}"
  ]
  ++ lib.optional static "-DCMAKE_SKIP_RPATH:BOOL=TRUE";

  propagatedBuildInputs = [ brotli ];

  postPatch = ''
    # without this binaries only get built if shared libs are disable
    sed 's@^if (NOT BUILD_SHARED_LIBS)$@if (TRUE)@g' -i CMakeLists.txt
  '';

  __structuredAttrs = true;

  meta = {
    description = "Webfont compression reference code";
    homepage = "https://github.com/google/woff2";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
