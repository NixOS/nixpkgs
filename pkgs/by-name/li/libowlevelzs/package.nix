{
  cmake,
  fetchFromGitHub,
  lib,
  stdenv,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libowlevelzs";
  version = "0.1.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "fogti";
    repo = "libowlevelzs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-y/EaMMsmJEmnptfjwiat4FC2+iIKlndC2Wdpop3t7vY=";
  };

  nativeBuildInputs = [ cmake ];

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "Zscheile Lowlevel (utility) library";
    homepage = "https://github.com/fogti/libowlevelzs";
    cmakeConfigModules = [ "LowlevelZS" ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sigmanificient ];
    platforms = lib.platforms.all;
  };
})
