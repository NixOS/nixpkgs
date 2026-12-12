{
  cmake,
  fetchFromGitHub,
  git,
  lib,
  libpulseaudio,
  libsndfile,
  libtiff,
  libwebp,
  pkg-config,
  SDL2,
  SDL2_image,
  SDL2_mixer,
  SDL2_net,
  stdenv,
  alsa-lib,
  enet
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "keeperfx";
  version = "1.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dkfans";
    repo = "keeperfx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4ejMhN0mvsbtrY36VP8AznGjD4WGAfIBwe+K0O9PWbo=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    git
  ];

  buildInputs = [
    SDL2
    SDL2_image
    SDL2_mixer
    SDL2_net
    libsndfile
    libwebp
    libtiff
    libpulseaudio
    alsa-lib
    enet
  ];

  buildPhase = ''
    ls -lah
  '';

  doInstallCheck = true;

  meta = {
    homepage = "https://keeperfx.net";
    description = "KeeperFX is an open-source remake and fan expansion of Dungeon Keeper.";
    changelog = "https://github.com/dkfans/keeperfx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [
      felixsinger
    ];
    platforms = lib.platforms.all;
  };
})
