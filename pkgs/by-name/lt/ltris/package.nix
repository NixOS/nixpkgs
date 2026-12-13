{
  lib,
  sdl2-compat,
  SDL2_mixer,
  SDL2_image,
  SDL2_ttf,
  directoryListingUpdater,
  fetchurl,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ltris";
  version = "2.0.4";

  src = fetchurl {
    url = "mirror://sourceforge/lgames/ltris2-${finalAttrs.version}.tar.gz";
    hash = "sha256-SCFQSV+dh7sTnVrxq+xwMDg8N/2z51pF6brWfq15jto=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    sdl2-compat
    SDL2_mixer
    SDL2_image
    SDL2_ttf
  ];

  configureFlags = [ "SDL2_CONFIG=${lib.getExe' (lib.getDev sdl2-compat) "sdl2-config"}" ];

  hardeningDisable = [ "format" ];

  passthru.updateScript = directoryListingUpdater {
    pname = "ltris2";
    inherit (finalAttrs) version;
    url = "https://lgames.sourceforge.io/LTris/";
    extraRegex = "(?!.*-win(32|64)).*";
  };

  meta = {
    homepage = "https://lgames.sourceforge.io/LTris/";
    description = "Tetris clone from the LGames series";
    license = lib.licenses.gpl3Plus;
    mainProgram = "ltris2";
    maintainers = with lib.maintainers; [ marcin-serwin ];
    platforms = lib.platforms.all;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
