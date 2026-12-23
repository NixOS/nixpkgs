{
  lib,
  stdenv,
  fetchurl,
  callPackage,
  cmake,
  gmp,
  halibut,
  ncurses,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "spigot";
  version = "20261009.b2c2295";

  src = fetchurl {
    url = "https://www.chiark.greenend.org.uk/~sgtatham/spigot/spigot-${finalAttrs.version}.tar.gz";
    hash = "sha256-JDPE4fZCSPbtZarMefVgc2BBLprKAc1S6r7IoG7DMa4=";
  };

  nativeBuildInputs = [
    cmake
    halibut
    perl
  ];

  buildInputs = [
    gmp
    ncurses
  ];

  outputs = [
    "out"
    "man"
  ];

  strictDeps = true;

  passthru.tests = {
    approximation = callPackage ./tests/approximation.nix {
      spigot = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://www.chiark.greenend.org.uk/~sgtatham/spigot/";
    description = "Command-line exact real calculator";
    mainProgram = "spigot";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kamadorueda ];
    platforms = lib.platforms.unix;
  };
})
