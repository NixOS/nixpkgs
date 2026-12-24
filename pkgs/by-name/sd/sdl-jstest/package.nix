{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  SDL2,
  ncurses,
  sdl3,
  nix-update-script,
}:

stdenv.mkDerivation {
  pname = "sdl-jstest";
  version = "0.2.2-unstable-2026-11-20";

  src = fetchFromGitHub {
    owner = "Grumbel";
    repo = "sdl-jstest";
    rev = "3f4933865fb0e01c789bc78d3b42eb8626790294";
    hash = "sha256-w1tVEVna0NA+z77fUlrF7sB8HUrOncYbnynURP7OYUo=";
  };

  buildInputs = [
    SDL2
    ncurses
    sdl3
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  cmakeFlags = [ (lib.cmakeBool "BUILD_SDL_JSTEST" false) ];

  doCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    homepage = "https://github.com/Grumbel/sdl-jstest";
    description = "Simple SDL joystick test application for the console";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      yuannan
    ];
    mainProgram = "sdl2-jstest";
  };
}
