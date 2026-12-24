{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  ninja,
  testers,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mutest";
  version = "0-unstable-2023-02-24";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "ebassi";
    repo = "mutest";
    rev = "18a20071773f7c4b75e82a931ef9b916b273b3e5";
    hash = "sha256-z0kASte0/I48Fgxhblu24MjGHidWomhfFOhfStGtPn4=";
  };

  nativeBuildInputs = [
    meson
    ninja
  ];

  doCheck = true;

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    updateScript = unstableGitUpdater { };
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    homepage = "https://github.com/ebassi/mutest";
    description = "BDD testing framework for C, inspired by Mocha";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jtojnar ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "mutest-1" ];
  };
})
