{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  SDL2,
  SDL2_ttf,
}:

let
  font = fetchurl {
    url = "http://kingbird.myphotos.cc/ee22d44076adb8a34d8e20df4be3730a/SnipesConsole.ttf";
    sha256 = "06n8gq18js0bv4svx84ljzhs9zmi81wy0zqcqj3b4g0rsrkr20a7";
  };

in
stdenv.mkDerivation {
  pname = "snipes";
  version = "20240317";

  src = fetchFromGitHub {
    owner = "Davidebyzero";
    repo = "Snipes";
    rev = "caa2ce036a9f6461ccdb7ef8306edbd126dd4081";
    sha256 = "sha256-iIoh5odCziX1cKs5qf4hJdXpUhy9kdht0YMLLfhvKZA=";
  };

  # Fix the build and run the SDL window on the main thread on macOS
  # https://github.com/Davidebyzero/Snipes/pull/21, remove once merged
  patches = [
    ./fix-building-on-macos.patch
    ./macos-main-thread.patch
  ];

  postPatch = ''
    substitute config-sample.h config.h \
      --replace-fail SnipesConsole.ttf $out/share/snipes/SnipesConsole.ttf
  '';

  enableParallelBuilding = true;

  makeFlags = [ "CXX=${stdenv.cc.targetPrefix}c++" ];

  buildInputs = [
    SDL2
    SDL2_ttf
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/bin snipes
    install -Dm644 -t $out/share/doc/snipes *.md
    install -Dm644 ${font} $out/share/snipes/SnipesConsole.ttf

    runHook postInstall
  '';

  meta = {
    description = "Modern port of the classic 1982 text-mode game Snipes";
    mainProgram = "snipes";
    homepage = "https://www.vogons.org/viewtopic.php?f=7&t=49073";
    license = lib.licenses.free; # This reverse-engineered source code is released with the original authors' permission.
    maintainers = with lib.maintainers; [
      peterhoeg
      cybershadow
      iedame
    ];
  };
}
