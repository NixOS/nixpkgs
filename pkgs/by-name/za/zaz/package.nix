{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  desktopToDarwinBundle,
  SDL,
  SDL_image,
  libgbm,
  libGL,
  libtheora,
  libvorbis,
  libogg,
  ftgl,
  freetype,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zaz";
  version = "1.0.1";

  src = fetchurl {
    url = "mirror://sourceforge/zaz/zaz-${finalAttrs.version}.tar.gz";
    sha256 = "1r3bmwny05zzmdalxm5ah2rray0nnsg1w00r30p47q6x2lpwj8ml";
  };

  postPatch = ''
    # clang: addition of default argument on redeclaration makes this constructor a default constructor
    substituteInPlace src/mixer.cpp \
      --replace-fail "Mixer::Mixer(MixerMode mmode = Realtime)" "Mixer::Mixer(MixerMode mmode)"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/{common.h,ballpath.h,scene.cpp,lineeditor.cpp,textureloader.cpp} \
      --replace-fail "<GL/gl.h>" "<OpenGL/gl.h>"
  '';

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];
  buildInputs = [
    (lib.getDev SDL)
    SDL_image
    libGL
    libtheora
    libvorbis.dev
    libogg
    ftgl
    freetype
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libgbm
  ];

  preConfigure = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export NIX_LDFLAGS+=" -L$SDKROOT/System/Library/Frameworks/OpenGL.framework/Versions/Current/Libraries"
  '';

  configureFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "ac_cv_header_GL_gl_h=yes"
  ];

  # Fix SDL include problems
  env.NIX_CFLAGS_COMPILE = "-I${lib.getDev SDL}/include/SDL -I${SDL_image}/include/SDL";
  # Fix linking errors
  makeFlags = [
    "ZAZ_LIBS+=-lSDL"
    "ZAZ_LIBS+=-lvorbis"
    "ZAZ_LIBS+=-ltheora"
    "ZAZ_LIBS+=-logg"
    "ZAZ_LIBS+=-ltheoraenc"
    "ZAZ_LIBS+=-ltheoradec"
    "ZAZ_LIBS+=-lvorbisfile"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "ZAZ_LIBS+=-lSDLmain"
    "ZAZ_LIBS+=-Wl,-framework,Cocoa"
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # desktopToDarwinBundle only looks for icons in share/icons and would blur
    # the 64x64 icon when scaling it up; point filtering keeps the pixels sharp
    for size in 16 32 128 256 512; do
      for scale in 1 2; do
        dir=''${size}x''${size}
        [[ $scale == 2 ]] && dir+=@2
        px=$((size * scale))
        filter=()
        if ((px > 64)); then filter=(-filter point); fi
        mkdir -p $out/share/icons/hicolor/$dir/apps
        magick $out/share/pixmaps/zaz.xpm "''${filter[@]}" -resize ''${px}x''${px} \
          $out/share/icons/hicolor/$dir/apps/zaz.png
      done
    done
  '';

  meta = {
    description = "Puzzle game about arranging balls in triplets, like Luxor, Zuma, or Puzzle Bobble";
    homepage = "https://zaz.sourceforge.net/";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      fgaz
      iedame
    ];
    platforms = lib.platforms.all;
    mainProgram = "zaz";
  };
})
