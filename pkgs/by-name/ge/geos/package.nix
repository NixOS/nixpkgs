{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  testers,

  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "geos";
  version = "3.15.1";

  src = fetchFromGitHub {
    owner = "libgeos";
    repo = "geos";
    tag = finalAttrs.version;
    hash = "sha256-VBEWOMDQ2jWYBUkxXWDqtXaR3gSJmdShBs4hYhyAR1w=";
  };

  nativeBuildInputs = [ cmake ];

  patches = lib.optionals stdenv.hostPlatform.isDarwin [
    # Skip FE_INVALID check on optimized Apple Clang builds.
    # Clang's optimizer spuriously raises FE_INVALID during NaN comparisons.
    # Upstream fix only covers x86_64: https://github.com/libgeos/geos/pull/1555
    ./darwin-fe-invalid.patch
  ];

  strictDeps = true;

  doCheck = true;

  checkFlags =
    # Floating point exceptions (FE_INVALID) on MacOS
    # https://github.com/libgeos/geos/issues/1492
    if stdenv.hostPlatform.isDarwin then
      [
        "ARGS=-E unit-geom-Envelope"
      ]
    else
      # avoid rebuild on non-Darwin platforms
      null;

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    geos = callPackage ./tests.nix { geos = finalAttrs.finalPackage; };
  };

  __structuredAttrs = true;

  meta = {
    description = "C/C++ library for computational geometry with a focus on algorithms used in geographic information systems (GIS) software";
    homepage = "https://libgeos.org";
    license = lib.licenses.lgpl21Only;
    mainProgram = "geosop";
    teams = [ lib.teams.geospatial ];
    pkgConfigModules = [ "geos" ];
    changelog = "https://github.com/libgeos/geos/releases/tag/${finalAttrs.src.tag}";
  };
})
