{
  lib,
  stdenv,
  fetchurl,
  SDL,
  SDL_image,
  SDL_mixer,
  SDL_net,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "njam";
  version = "1.25";

  src = fetchurl {
    url = "mirror://sourceforge/njam/njam-${finalAttrs.version}-src.tar.gz";
    sha256 = "0ysvqw017xkvddj957pdfmbmji7qi20nyr7f0zxvcvm6c7d3cc7s";
  };

  postPatch = ''
    # Configure runs sdl-config by name
    substituteInPlace configure \
      --replace-fail '`sdl-config' '`${lib.getExe' (lib.getDev SDL) "sdl-config"}'
  '';

  preBuild = ''
    rm src/*.o
  '';

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    SDL
    SDL_image
    SDL_mixer
    SDL_net
  ];

  # Skip the PATH check for sdl-config, which postPatch calls by full path
  configureFlags = [ "ac_cv_prog_SDL_CONFIG=yes" ];

  hardeningDisable = [ "format" ];

  patches = [ ./logfile.patch ];

  meta = {
    homepage = "https://trackballs.sourceforge.net/";
    description = "Cross-platform pacman-like game";
    mainProgram = "njam";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
