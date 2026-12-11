{
  lib,
  stdenv,
  fetchgit,
  libx11,
  xorgproto,
  libxt,
  libxaw,
  libsm,
  libice,
  libxmu,
  libxext,
  gnuchess,
  texinfo,
  libxpm,
  pkg-config,
  librsvg,
  cairo,
  pango,
  gtk3,
  autoreconfHook,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xboard";
  version = "4.9.1-unstable-2026-08-03";

  src = fetchgit {
    url = "https://https.git.savannah.gnu.org/git/xboard.git";
    rev = "46b3c1d4ea45529cb2054516ff50feb902628d1c";
    sha256 = "sha256-P21e6ikimEvm0k98RCeEuvC/ZVtWbosXzioOB18tUbI=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    perl
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    texinfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    texinfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];
  buildInputs = [
    libx11
    xorgproto
    libxt
    libxaw
    libsm
    libice
    libxmu
    libxext
    gnuchess
<<<<<<< HEAD
<<<<<<< HEAD
    texinfo
=======
<<<<<<< HEAD
    texinfo
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    texinfo
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    libxpm
    librsvg
    cairo
    pango
    gtk3
  ];

  preConfigure = ''
    patchShebangs .
  '';

  meta = {
    description = "GUI for chess engines";
    mainProgram = "xboard";
    homepage = "https://www.gnu.org/software/xboard/";
    maintainers = with lib.maintainers; [ raskin ];
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl3Plus;
  };
})
