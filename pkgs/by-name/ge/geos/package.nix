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
  version = "3.14.2";

  src = fetchFromGitHub {
    owner = "libgeos";
    repo = "geos";
    tag = finalAttrs.version;
    hash = "sha256-xVQyKC7X+mORragHClyL/6MplbMY6tZnM8ZdTa+e8GI=";
  };

  nativeBuildInputs = [ cmake ];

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
    changelog = "https://github.com/libgeos/geos/releases/tag/${finalAttrs.finalPackage.version}";
  };
})
