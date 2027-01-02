{
  bashNonInteractive,
  clangStdenv,
  cmake,
  cmark,
  curl,
  fetchFromGitHub,
  fmt,
  fontconfig,
  freetype,
  giflib,
  harfbuzzFull,
  lib,
  libGL,
  libicns,
  libjpeg,
  libpng,
  libwebp,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  ninja,
  pixman,
  pkg-config,
  skia-aseprite,
  tinyxml-2,
  xvfb-run,
  zlib,
}:

clangStdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "aseprite";
  version = "1.3.18.7";

  src = fetchFromGitHub {
    owner = "aseprite";
    repo = "aseprite";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-fT+PJcESc4ODeGtbeVclrCkmDqnTzsUFZtCysZa+dP0=";
  };

  asepriteStrings = fetchFromGitHub {
    owner = "aseprite";
    repo = "strings";
    rev = "0a3cef0b825be6b4e18dff331386380181b1d743";
    hash = "sha256-vPZ3ZryfDO+jWsMskzkR06tAiztx2CUdh7DiHZk1xXw=";
  };

  # Translation files are copied without overwriting existing ones to preserve
  # the potentially more up-to-date English file from the main source.
  postUnpack = ''
    cp --no-clobber ${finalAttrs.asepriteStrings}/* "$sourceRoot/data/strings"
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ]
  ++ lib.optional clangStdenv.hostPlatform.isDarwin libicns;

  buildInputs = [
    cmark
    curl
    fmt
    fontconfig
    freetype
    giflib
    harfbuzzFull
    libjpeg
    libpng
    libwebp
    pixman
    skia-aseprite
    tinyxml-2
    zlib
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [
    bashNonInteractive # For the thumbnailer shebang.
    libGL
    libx11
    libxcb
    libxcursor
    libxext
    libxi
    libxrandr
  ];

  patches = [ ./system-libraries.patch ];

  postPatch = ''
    substituteInPlace src/ver/CMakeLists.txt \
      --replace-fail '"1.x-dev"' '"${finalAttrs.version}"'

    # fmt 12.2 no longer exposes fmt::format through fmt/core.h.
    substituteInPlace src/app/i18n/strings.h \
      --replace-fail '"fmt/core.h"' '"fmt/format.h"'

    # Fix build on Darwin with `-Werror=format-security`
    # (NSLog requires a string-literal format)
    substituteInPlace laf/os/osx/logger.mm \
      --replace-fail 'NSLog([NSString stringWithUTF8String:error]);' 'NSLog(@"%@", [NSString stringWithUTF8String:error]);'
  '';

  cmakeFlags = [
    "-DENABLE_DESKTOP_INTEGRATION=ON"
    "-DENABLE_UPDATER=OFF"
    "-DUSE_SHARED_CMARK=ON"
    "-DUSE_SHARED_CURL=ON"
    "-DUSE_SHARED_FREETYPE=ON"
    "-DUSE_SHARED_GIFLIB=ON"
    "-DUSE_SHARED_HARFBUZZ=ON"
    "-DUSE_SHARED_LIBPNG=ON"
    "-DUSE_SHARED_PIXMAN=ON"
    "-DUSE_SHARED_TINYXML=ON"
    "-DUSE_SHARED_ZLIB=ON"
    # Don't install libarchive's tools, libraries or man pages.
    "-DENABLE_UNZIP=OFF"
    "-DENABLE_INSTALL=OFF"
    # UI backend.
    "-DLAF_BACKEND=skia"
    "-DLAF_WITH_EXAMPLES=OFF"
    "-DSKIA_DIR=${skia-aseprite}"
    "-DSKIA_LIBRARY_DIR=${skia-aseprite}/lib"
  ];

  # `libskia.a` is static, so its deps must be linked explicitly on Darwin
  # (otherwise we hit undefined `_jpeg_*`/`_WebP*` symbols, e.g. in the thumbnailer).
  env.NIX_LDFLAGS = lib.optionalString clangStdenv.hostPlatform.isDarwin "-ljpeg -lwebp -lwebpdemux -lwebpmux";

  postInstall = ''
    # Install desktop icons.
    src="$out/share/aseprite/data/icons"
    for size in 16 32 48 64 128 256; do
      dst="$out"/share/icons/hicolor/"$size"x"$size"
      install -Dm644 "$src"/ase"$size".png "$dst"/apps/aseprite.png
      install -Dm644 "$src"/doc"$size".png "$dst"/mimetypes/image-x-aseprite.png
    done
    # Delete unneeded artifacts of bundled libraries.
    rm -rf "$out"/{include,lib}
  ''
  + lib.optionalString clangStdenv.hostPlatform.isLinux ''
    substituteInPlace "$out/bin/aseprite-thumbnailer" \
      --replace-fail 'aseprite -b' "$out/bin/aseprite -b"
    substituteInPlace "$out/share/thumbnailers/aseprite.thumbnailer" \
      --replace-fail '=aseprite-thumbnailer' "=$out/bin/aseprite-thumbnailer"
  ''
  + lib.optionalString clangStdenv.hostPlatform.isDarwin ''
    install -d "$out/Applications"
    if [ -d "$out/bin/aseprite.app" ]; then
      rm -rf "$out/Applications/Aseprite.app"
      mv "$out/bin/aseprite.app" "$out/Applications/Aseprite.app"
    fi
    # Generate the `.icns` files referenced by Info.plist from the shipped PNGs.
    res="$out/Applications/Aseprite.app/Contents/Resources"
    icons="$res/data/icons"
    if [ -d "$icons" ] && command -v png2icns >/dev/null; then
      for spec in "Aseprite ase" "Document doc" "Extension ext"; do
        set -- $spec
        name="$1"
        prefix="$2"
        png2icns "$res/$name.icns" \
          "$icons/''${prefix}16.png" \
          "$icons/''${prefix}32.png" \
          "$icons/''${prefix}128.png" \
          "$icons/''${prefix}256.png"
      done
    fi
    ln -s "$out/Applications/Aseprite.app/Contents/MacOS/aseprite" "$out/bin/aseprite"
  '';

  doInstallCheck = clangStdenv.hostPlatform.isLinux;
  nativeInstallCheckInputs = [ xvfb-run ];

  installCheckPhase = ''
    runHook preInstallCheck

    export HOME="$TMPDIR"
    pushd ../tests
    ASEPRITE="$out/bin/aseprite" xvfb-run -a bash run-tests.sh
    "$out/bin/aseprite-thumbnailer" sprites/abcd.aseprite thumbnail.png 64
    test -s thumbnail.png
    popd

    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Animated sprite editor and pixel art tool";
    longDescription = ''
      Aseprite is a program to create animated sprites. Its main features are:
        - Sprites are composed by layers & frames (as separated concepts).
        - Supported color modes: RGBA, Indexed (palettes up to 256 colors), and Grayscale.
        - Load/save sequence of PNG files and GIF animations (and FLC, FLI, JPG, BMP, PCX, TGA).
        - Export/import animations to/from Sprite Sheets.
        - Tiled drawing mode, useful to draw patterns and textures.
        - Undo/Redo for every operation.
        - Real-time animation preview.
        - Multiple editors support.
        - Pixel-art specific tools like filled Contour, Polygon, Shading mode, etc.
        - Onion skinning.
    '';
    homepage = "https://www.aseprite.org/";
    changelog = "https://github.com/aseprite/aseprite/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.iamanaws ];
    mainProgram = "aseprite";
    mainDarwinApp = "Aseprite.app";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
