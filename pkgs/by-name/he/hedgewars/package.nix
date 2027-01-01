{
  cargo,
  cmake,
  fetchurl,
  ffmpeg,
  fpc,
  lib,
  libglut,
  lua5_1,
  physfs,
  pkg-config,
  qt6,
  rustc,
  rustPlatform,
  SDL2,
  SDL2_image,
  SDL2_mixer,
  SDL2_net,
  SDL2_ttf,
  stdenv,
  withServer ? true,
}:

let
  inherit (qt6) qtbase qttools wrapQtAppsHook;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hedgewars";
  version = "1.1.0";

  src = fetchurl {
    url = "https://hedgewars.org/download/releases/hedgewars-src-${finalAttrs.version}.tar.bz2";
    hash = "sha256-O8UWXJ5FZZkaJUHvcjz1MTXNWWCn8mz2DCOMMznNuUc=";
  };

  cargoRoot = "rust";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-LhoSeOJ5+1LGRVvU0CnY5dDUd7yfqhCBp0ZWGhhDcH8=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    fpc
    pkg-config
    qttools
    wrapQtAppsHook
  ]
  ++ lib.optionals withServer [
    rustPlatform.cargoSetupHook
    cargo
    rustc
  ];

  buildInputs = [
    ffmpeg
    lua5_1
    physfs
    qtbase
    SDL2
    SDL2_image
    SDL2_mixer
    SDL2_net
    SDL2_ttf
  ];

  cmakeFlags = [
    "-DNOVERSIONINFOUPDATE=ON"
    "-DNOSERVER=${if withServer then "OFF" else "ON"}"
  ];

  meta = {
    description = "Funny turn-based artillery game, featuring fighting hedgehogs";
    homepage = "https://hedgewars.org/";
    license = with lib.licenses; [
      gpl2Only

      # Assets
      fdl12Only

      # Fonts
      bitstreamVera
      asl20
    ];
    longDescription = ''
      Each player controls a team of several hedgehogs. During the course of
      the game, players take turns with one of their hedgehogs. They then use
      whatever tools and weapons are available to attack and kill the
      opponents' hedgehogs, thereby winning the game. Hedgehogs may move
      around the terrain in a variety of ways, normally by walking and jumping
      but also by using particular tools such as the "Rope" or "Parachute", to
      move to otherwise inaccessible areas. Each turn is time-limited to
      ensure that players do not hold up the game with excessive thinking or
      moving.

      A large variety of tools and weapons are available for players during
      the game: Grenade, Cluster Bomb, Bazooka, UFO, Homing Bee, Shotgun,
      Desert Eagle, Fire Punch, Baseball Bat, Dynamite, Mine, Rope, Pneumatic
      pick, Parachute. Most weapons, when used, cause explosions that deform
      the terrain, removing circular chunks. The landscape is an island
      floating on a body of water, or a restricted cave with water at the
      bottom. A hedgehog dies when it enters the water (either by falling off
      the island, or through a hole in the bottom of it), it is thrown off
      either side of the arena or when its health is reduced, typically from
      contact with explosions, to zero (the damage dealt to the attacked
      hedgehog or hedgehogs after a player's or CPU turn is shown only when
      all movement on the battlefield has ceased).'';
    maintainers = with lib.maintainers; [
      kragniz
      fpletz
    ];
    platforms = lib.platforms.linux;
  };
})
