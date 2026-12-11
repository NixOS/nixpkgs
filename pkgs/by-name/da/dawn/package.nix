{
  lib,
  stdenv,
  fetchurl,
  tk,
  makeWrapper,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation rec {
  pname = "dawn";
  version = "3.91a";

  src = fetchurl {
    url = "https://geant4.kek.jp/~tanaka/src/dawn_${
      builtins.replaceStrings [ "." ] [ "_" ] version
    }.tgz";
    hash = "sha256-gdhV6tERdoGxiCQt0L46JOAF2b1AY/0r2pp6eU689fQ=";
  };

  postPatch = ''
    substituteInPlace Makefile \
      --replace 'CC =' 'CC = $(CXX) #' \
      --replace 'INSTALL_DIR =' "INSTALL_DIR = $out/bin#"
  '';

  nativeBuildInputs = [ makeWrapper ];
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
  buildInputs = [
    bashNonInteractive # Shebangs of DAWN_GUI, dawninetd and dawnunixd
  ];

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

  dontConfigure = true;

  preInstall = ''
    mkdir -p "$out/bin"
  '';

  postInstall = ''
    wrapProgram "$out/bin/DAWN_GUI" \
      --prefix PATH : ${lib.makeBinPath [ tk ]}
  '';

  meta = {
    description = "Vectorized 3D PostScript processor with analytical hidden line/surface removal";
    license = lib.licenses.unfree;
    homepage = "https://geant4.kek.jp/~tanaka/DAWN/About_DAWN.html";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ veprbl ];
  };
}
