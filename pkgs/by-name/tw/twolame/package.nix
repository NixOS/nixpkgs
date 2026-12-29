{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libsndfile,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {

  pname = "twolame";
  version = "2017-09-27";

  src = fetchFromGitHub {
    owner = "njh";
    repo = "twolame";
    rev = "977c8ac55d8ca6d5f35d1d413a119dac2b3b0333";
    hash = "sha256-/Tgfz6ZPyVUspCeITvMWUydOau3xmvlTi7j95xHzA+c=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = [ libsndfile ];

  strictDeps = true;

  configureFlags = [ "CFLAGS=-std=gnu17" ];

  doCheck = false; # fails with "../build-scripts/test-driver: line 107: -Mstrict: command not found"

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    version = "0.4.0";
  };

  __structuredAttrs = true;

  meta = {
    description = "MP2 encoder";
    mainProgram = "twolame";
    longDescription = ''
      TwoLAME is an optimised MPEG Audio Layer 2 (MP2) encoder based on
      tooLAME by Mike Cheng, which in turn is based upon the ISO dist10
      code and portions of LAME.
    '';
    homepage = "https://www.twolame.org/";
    license = lib.licenses.lgpl2Plus;
    platforms = with lib.platforms; unix;
    maintainers = [ ];
    pkgConfigModules = [ "twolame" ];
  };
})
