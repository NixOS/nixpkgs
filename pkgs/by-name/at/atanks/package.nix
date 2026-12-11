{
  lib,
  stdenv,
  fetchurl,
  allegro,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "atanks";
  version = "6.6";

  src = fetchurl {
    url = "mirror://sourceforge/project/atanks/atanks/atanks-${finalAttrs.version}/atanks-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-vGse/J/H52JPrR2DUtcuknvg+6IWC7Jbtri9bGNwv0M=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail 'allegro-config' '${lib.getExe' allegro "allegro-config"}'
  '';

  strictDeps = true;
  __structuredAttrs = true;

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [ allegro ];

  makeFlags = [
    "PREFIX=$(out)/"
    "INSTALL=install"
    "CXX=g++"
  ];

  meta = {
    description = "Atomic Tanks ballistics game";
    mainProgram = "atanks";
    homepage = "http://atanks.sourceforge.net/";
    maintainers = [ lib.maintainers.raskin ];
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl2Plus;
  };
})
