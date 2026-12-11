{
  lib,
  stdenv,
  fetchzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unrar";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "7.3.2";
=======
<<<<<<< HEAD
  version = "7.3.2";
=======
  version = "7.3.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "7.3.3";
=======
  version = "7.3.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchzip {
    url = "https://www.rarlab.com/rar/unrarsrc-${finalAttrs.version}.tar.gz";
    stripRoot = false;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zaeQ+w9T95xx5GDluTaRf9onqyybiMYXtcrr++izBDE=";
=======
<<<<<<< HEAD
    hash = "sha256-zaeQ+w9T95xx5GDluTaRf9onqyybiMYXtcrr++izBDE=";
=======
    hash = "sha256-zMux+5fKRBWF24t2U3sPWlefZZeQ4CV+0Tu4HT0WkvE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-zMux+5fKRBWF24t2U3sPWlefZZeQ4CV+0Tu4HT0WkvE=";
=======
    hash = "sha256-zaeQ+w9T95xx5GDluTaRf9onqyybiMYXtcrr++izBDE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = finalAttrs.src.name;

  postPatch = ''
    substituteInPlace unrar/makefile \
      --replace-fail "CXX=" "#CXX=" \
      --replace-fail "STRIP=" "#STRIP=" \
      --replace-fail "AR=" "#AR="
  '';

  outputs = [
    "out"
    "dev"
  ];

  # `make {unrar,lib}` call `make clean` implicitly
  # separate build into different dirs to avoid deleting them
  buildPhase = ''
    runHook preBuild

    cp -a unrar libunrar
    make -C libunrar lib -j$NIX_BUILD_CORES
    make -C unrar -j$NIX_BUILD_CORES

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 unrar/unrar -t $out/bin/
    install -Dm644 unrar/{acknow.txt,license.txt} -t $out/share/doc/unrar/

    install -Dm755 libunrar/libunrar.so -t $out/lib/
    install -Dm644 libunrar/dll.hpp -t $dev/include/unrar/

    runHook postInstall
  '';

  setupHook = ./setup-hook.sh;

  meta = {
    description = "Utility for RAR archives";
    homepage = "https://www.rarlab.com/";
    license = lib.licenses.unfreeRedistributable;
    mainProgram = "unrar";
    maintainers = with lib.maintainers; [ wegank ];
    platforms = lib.platforms.all;
  };
})
