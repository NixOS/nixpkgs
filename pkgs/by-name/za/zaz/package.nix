{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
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

  meta = {
    description = "Puzzle game about arranging balls in triplets, like Luxor, Zuma, or Puzzle Bobble";
    homepage = "https://zaz.sourceforge.net/";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.all;
    mainProgram = "zaz";
  };
})
