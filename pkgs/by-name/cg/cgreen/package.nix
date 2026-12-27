{
  lib,
  stdenv,
  fetchFromGitHub,
  binutils,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cgreen";
  version = "1.7.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "cgreen-devs";
    repo = "cgreen";
    tag = finalAttrs.version;
    hash = "sha256-7wdVMIRLMUopL8cNEtOjpb+Y78kBcR60m4rgJQgjDjg=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeFeature "NM_EXECUTABLE" (lib.getExe' binutils "nm"))
  ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    homepage = "https://github.com/cgreen-devs/cgreen";
    description = "Modern Unit Test and Mocking Framework for C and C++";
    mainProgram = "cgreen-runner";
    license = lib.licenses.isc;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "cgreen" ];
  };
})
