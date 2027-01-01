{
  lib,
  stdenv,
  fetchurl,
  bison,
  flex,
  perl,
  curl,
  libpng,
  giflib,
  alsa-lib,
  readline,
  libGLU,
  libGL,
  pkg-config,
  gtk3,
  glew,
  SDL,
  SDL_image,
  dos2unix,
  xa,
  file,
  wrapGAppsHook3,
  xdg-utils,
  libevdev,
  pulseaudio,
  desktop-file-utils,
  adwaita-icon-theme,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vice";
  version = "3.11";

  src = fetchurl {
    url = "mirror://sourceforge/vice-emu/vice-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-4aAedLJ35lGxihWlHZqcY1vJds52zmeMoACaFzklDJY=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    bison
    desktop-file-utils
    dos2unix
    file
    flex
    perl
    pkg-config
    wrapGAppsHook3
    xa
    xdg-utils
  ];

  buildInputs = [
    curl
    giflib
    glew
    gtk3
    libGL
    libGLU
    libpng
    readline
    SDL
    SDL_image
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libevdev
    pulseaudio
  ];

  configureFlags = [
    "--enable-gtk3ui"
    "--disable-pdf-docs"
    "--with-gif"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--enable-sdl2ui"
    "--enable-desktop-files"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--disable-arch"
  ];

  env = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    LIBS = "-lGL";
  };

  preConfigure = ''
    patchShebangs .
  '';

  enableParallelBuilding = true;

  preInstall = ''
    # env var for `desktop-file-install`
    export DESKTOP_FILE_INSTALL_DIR=$out/share/applications
    mkdir -p $DESKTOP_FILE_INSTALL_DIR
  '';

  postInstall = ''
    for binary in vsid x128 x64 x64dtv xcbm2 xpet xplus4 xscpu64 xvic; do
      for size in 16 24 32 48 64 256; do
        install -D data/common/vice-''${binary}_''${size}.png $out/share/icons/hicolor/''${size}x''${size}/apps/vice-''${binary}.png
      done
      install -D data/common/vice-''${binary}_1024.svg $out/share/icons/hicolor/scalable/apps/vice-''${binary}.svg
    done
  '';

  # macOS has no system-wide GTK icon theme
  preFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    gappsWrapperArgs+=(--prefix XDG_DATA_DIRS : "${adwaita-icon-theme}/share")
  '';

  meta = {
    description = "Emulators for a variety of 8-bit Commodore computers";
    homepage = "https://vice-emu.sourceforge.io/";
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.nekowinston ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
