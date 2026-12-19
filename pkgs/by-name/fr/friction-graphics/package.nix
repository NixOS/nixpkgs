{
  lib,
  clangStdenv,
  cmake,
  expat,
  fetchFromGitHub,
  fetchpatch2,
  ffmpeg_6,
  fontconfig,
  freetype,
  glib,
  harfbuzzFull,
  libGL,
  libGLU,
  libjpeg_turbo,
  libpng,
  libsForQt5,
  libunwind,
  libwebp,
  ninja,
  pcre2,
  pkg-config,
  python3,
  libx11,
  zlib,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "friction";
  version = "1.0.0";
  src = fetchFromGitHub {
    owner = "friction2d";
    repo = "friction";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6sBHwyqcyJwccWCVW5w5R90bYBBMP/L1ROREM5bf16I=";
    fetchSubmodules = true;
  };

  patches = [
    # https://github.com/friction2d/friction/pull/837
    (fetchpatch2 {
      name = "ffmpeg-6.patch";
      url = "https://github.com/friction2d/friction/commit/d3815dbaa0898cc52f3b9d692a5b89f093a51952.patch?full_index=1";
      hash = "sha256-aL5dSjJwNHAMQxn5OOsjlbP+a8NIV6LBjrl56sEniss=";
    })
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
    libsForQt5.wrapQtAppsHook
  ];

  buildInputs = [
    expat
    ffmpeg_6
    fontconfig
    freetype
    glib
    harfbuzzFull
    libGL
    libGLU
    libjpeg_turbo
    libpng
    libsForQt5.qscintilla
    libsForQt5.qtbase
    libsForQt5.qtdeclarative
    libsForQt5.qtmultimedia
    libsForQt5.qtwayland
    libunwind
    libwebp
    pcre2
    zlib
  ]
  ++ lib.optionals (!clangStdenv.hostPlatform.isDarwin) [
    libx11
  ];

  cmakeFlags = [
    "-DQSCINTILLA_INCLUDE_DIRS=${libsForQt5.qscintilla}/include"
    "-DQSCINTILLA_LIBRARIES_DIRS=${libsForQt5.qscintilla}/lib/"
    "-DQSCINTILLA_LIBRARIES=${
      if clangStdenv.hostPlatform.isDarwin then "libqscintilla2.dylib" else "libqscintilla2.so"
    }"
    "-DCMAKE_INSTALL_RPATH=${lib.makeLibraryPath finalAttrs.buildInputs}"
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [
    "-DCMAKE_OSX_DEPLOYMENT_TARGET=12.7"
    "-DMAC_DEPLOY=ON"
  ];

  postPatch = ''
    grep -rl 'hb' src/skia | xargs sed -Ei 's/(["<])(hb.*\.h)/\1harfbuzz\/\2/'
  '';

  meta = {
    description = "Vector motion graphics program";
    longDescription = "Friction is a powerful and versatile motion graphics application that allows you to create stunning vector and raster animations for web and video platforms with ease.";
    homepage = "https://friction.graphics/";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      iedame
      socksy
    ];
    mainProgram = "friction";
  };
})
