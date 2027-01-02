{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flatbuffers";
  version = "25.12.19";

  src = fetchFromGitHub {
    owner = "google";
    repo = "flatbuffers";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I4PthsQOOV8tsi5uRYudyqBPcbE+ZH8Q9j0Ms4HP9Ec=";
  };

  nativeBuildInputs = [
    cmake
    python3
  ];

  cmakeFlags = [
    (lib.cmakeBool "FLATBUFFERS_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "FLATBUFFERS_OSX_BUILD_UNIVERSAL" false)
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  checkTarget = "test";

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Memory Efficient Serialization Library";
    longDescription = ''
      FlatBuffers is an efficient cross platform serialization library for
      games and other memory constrained apps. It allows you to directly
      access serialized data without unpacking/parsing it first, while still
      having great forwards/backwards compatibility.
    '';
    homepage = "https://google.github.io/flatbuffers/";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.teh ];
    mainProgram = "flatc";
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "flatbuffers" ];
    cmakeConfigModules = [ "flatbuffers" ];
  };
})
