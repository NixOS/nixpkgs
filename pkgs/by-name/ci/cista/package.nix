{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cista";
  version = "0.16";

  src = fetchFromGitHub {
    owner = "felixguendling";
    repo = "cista";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q7IDQckFa/iMZ/f3Bim/yWyKCGqsNxJJ5C9PTToFZYI=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [ (lib.cmakeBool "CISTA_INSTALL" true) ];

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
  };

  meta = {
    homepage = "https://cista.rocks";
    description = "Simple, high-performance, zero-copy C++ serialization & reflection library";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.sigmanificient ];
    cmakeConfigModules = [ "cista" ];
    platforms = lib.platforms.all;
  };
})
