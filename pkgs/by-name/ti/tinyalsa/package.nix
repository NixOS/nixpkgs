{
  lib,
  stdenv,
  testers,
  unstableGitUpdater,
  fetchFromGitHub,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tinyalsa";
  version = "2.0.0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "tinyalsa";
    repo = "tinyalsa";
    rev = "0310596b6a50ac413fb8bfaa66385c4f01e8debb";
    hash = "sha256-KZ8DbSEWZsEldGK/nl46/f1AdRanIWwp9pmhPdtV++E=";
  };

  separateDebugInfo = true;
  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "dev"
    "bin"
  ];

  nativeBuildInputs = [
    meson
    ninja
  ];

  passthru = {
    updateScript = unstableGitUpdater {
      tagPrefix = "v";
    };
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = false;
    };
  };

  meta = {
    homepage = "https://github.com/tinyalsa/tinyalsa";
    description = "Tiny library to interface with ALSA in the Linux kernel";
    license = lib.licenses.mit;
    pkgConfigModules = [ "tinyalsa" ];
    maintainers = with lib.maintainers; [ AAAAAASomeThingsFailToEvaluate ];
    platforms = with lib.platforms; linux;
  };
})
