{
  lib,
  stdenv,
  fetchurl,
  makeDesktopItem,
  copyDesktopItems,
  SDL,
  lua5_1,
  pkg-config,
  SDL_mixer,
  SDL_image,
  SDL_ttf,
  imagemagick,
  libx11,
}:

stdenv.mkDerivation rec {
  pname = "fish-fillets-ng";
  version = "1.0.1";

  src = fetchurl {
    url = "mirror://sourceforge/fillets/fillets-ng-${version}.tar.gz";
    sha256 = "1nljp75aqqb35qq3x7abhs2kp69vjcj0h1vxcpdyn2yn2nalv6ij";
  };
  data = fetchurl {
    url = "mirror://sourceforge/fillets/fillets-ng-data-${version}.tar.gz";
    sha256 = "169p0yqh2gxvhdilvjc2ld8aap7lv2nhkhkg4i1hlmgc6pxpkjgh";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
    imagemagick
  ];

  buildInputs = [
    SDL
    lua5_1
    SDL_mixer
    SDL_image
    SDL_ttf
    libx11 # UTF-8 window title
  ];

  # pass in correct sdl-config for cross builds
  env.SDL_CONFIG = lib.getExe' (lib.getDev SDL) "sdl-config";

  makeFlags = [
    "AR=${stdenv.cc.targetPrefix}ar"
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "fish-fillets-ng";
      exec = "fillets";
      icon = "fish-fillets-ng";
      desktopName = "Fish Fillets";
      comment = "Puzzle game about witty fish saving the world sokoban-style";
      categories = [
        "Game"
        "LogicGame"
      ];
    })
  ];

  postInstall = ''
    mkdir -p $out/share/games/fillets-ng
    tar -xf ${data} -C $out/share/games/fillets-ng --strip-components=1
    mkdir -p $out/share/icons/hicolor/32x32/apps
    magick ${./icon.xpm} $out/share/icons/hicolor/32x32/apps/fish-fillets-ng.png
  '';

  meta = {
    description = "Puzzle game";
    mainProgram = "fillets";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ raskin ];
    platforms = lib.platforms.linux;
    homepage = "https://fillets.sourceforge.net/";
  };
}
