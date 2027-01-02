{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fenics-ffcx";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "fenics";
    repo = "ffcx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XbDuhOvYySShHUcORQH9RorJ77ZuMZDaMdr4hPrJciI=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ];

  cmakeDir = "../cmake";

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ];

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://fenicsproject.org";
    downloadPage = "https://github.com/fenics/ffcx";
    description = "UFCx interface header for finite element kernels";
    changelog = "https://github.com/fenics/ffcx/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      unlicense
      lgpl3Plus
    ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "ufcx" ];
    cmakeConfigModules = [ "ufcx" ];
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
