{
  SDL2,
  cmake,
  curlMinimal,
  expat,
  fetchFromGitHub,
  jansson,
  lib,
  libGL,
  libx11,
  libjpeg,
  libpng,
  libsndfile,
  minizip,
  nix-update-script,
  pcre2,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ezquake";
  version = "3.6.9";

  src = fetchFromGitHub {
    owner = "QW-Group";
    repo = "ezquake-source";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-AJe7ZvF88gKrW6IsTLpYI7RmzetFGZifntHzX7aNcG4=";
  };

  postPatch = ''
    substituteInPlace src/fs.h \
      --replace-fail '"unzip.h"' '<minizip/unzip.h>'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    SDL2
    curlMinimal
    expat
    jansson
    libGL
    libx11
    libjpeg
    libpng
    libsndfile
    minizip
    pcre2
  ];

  enableParallelBuilding = true;

  installPhase =
    let
      sys = lib.last (lib.splitString "-" stdenv.hostPlatform.system);
      arch = lib.head (lib.splitString "-" stdenv.hostPlatform.system);
    in
    ''
      runHook preInstall

      install -D \
        ezquake-${sys}-${arch} $out/bin/${finalAttrs.meta.mainProgram}

      runHook postInstall
    '';

  postInstall = ''
    install -Dm644 ../dist/linux/io.github.ezQuake.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/io.github.ezQuake.desktop \
      --replace-fail "Exec=ezquake.sh" "Exec=ezquake"
    for size in 48 64 128; do
      install -Dm644 ../dist/linux/io.github.ezQuake.$size.png \
        $out/share/icons/hicolor/''${size}x$size/apps/io.github.ezQuake.png
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://ezquake.com/";
    description = "Modern QuakeWorld client focused on competitive online play";
    mainProgram = "ezquake";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ edwtjo ];
  };
})
