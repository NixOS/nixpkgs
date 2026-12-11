{
  lib,
  stdenv,
  apple-sdk_26,
  darwinMinVersionHook,
  cacert,
  fetchFromGitHub,
  pdfjs,
  chromium-hsts-preload-list,
  cmake,
  gitMinimal,
  ninja,
  pkg-config,
  curlFull, # Websocket support
  libavif,
  libicns,
  angle, # libEGL
  brotli,
  cpptrace,
  glib,
  glslang,
  harfbuzz,
  libdrm,
  libGL,
  libjpeg_turbo,
  libpng,
  libpsl,
  libxml2,
  libedit,
  libpulseaudio,
  libwebp,
  mimalloc,
  openssl,
  perl,
  python3,
  qt6Packages,
  woff2,
  wuffs,
  cargo,
  fast-float,
  ffmpeg,
  fontconfig,
  rustPlatform,
  rustc,
  rcodesign,
  makeWrapper,
  simdutf,
  skia,
  nixosTests,
  unstableGitUpdater,
  _experimental-update-script-combinators,
  common-updater-scripts,
  libtommath,
  sdl3,
  icu78,
  simdjson,
  sqlite,
  vulkan-headers,
  vulkan-loader,
  vulkan-memory-allocator,
  zlib,
  zmij,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ladybird";
  version = "0-unstable-2026-11-01";

  src = fetchFromGitHub {
    owner = "LadybirdBrowser";
    repo = "ladybird";
    rev = "7ec8a4e31c2690dbede396ca5abee52c5050d895";
    hash = "sha256-DMmHl2bV4aucB8BU9K3IHC/0ecF+JTyQpeqGj6aGWnw=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-o4MoxCSyhKp8jtkyTnTgue0JvVbBqGQshb9+UvppICg=";
  };

  patches = lib.optionals stdenv.hostPlatform.isDarwin [
    # https://github.com/LadybirdBrowser/ladybird/issues/11891
    ./darwin-build.patch
  ];

  postPatch = ''
    sed -i '/iconutil/d' UI/CMakeLists.txt

    # https://github.com/LadybirdBrowser/ladybird/pull/12751
    # New Rust releases can deprecate APIs used by this snapshot.
    substituteInPlace Meta/CMake/rust_crate.cmake \
      --replace-fail 'set(RUSTC_TARGET_FLAGS -Dwarnings ' 'set(RUSTC_TARGET_FLAGS '

    # Upstream suffixes its reduced FFmpeg build to coexist with system FFmpeg.
    # Use nixpkgs' FFmpeg, which already provides the additional decoders.
    substituteInPlace Meta/CMake/check_for_dependencies.cmake \
      --replace-fail libavcodec-ladybird libavcodec \
      --replace-fail libavutil-ladybird libavutil \
      --replace-fail libswresample-ladybird libswresample

    perl -0pi -e \
      's/find_package\(ICU 78\.[0-9]+ EXACT REQUIRED COMPONENTS data i18n uc\)/find_package(ICU ${icu78.version} EXACT REQUIRED COMPONENTS data i18n uc)/ or die "ICU dependency not found\n"' \
      Meta/CMake/check_for_dependencies.cmake

    # Install the same PDF viewer assets and integration patch as the vcpkg build.
    cp -r ${pdfjs}/share/pdf.js pdfjs
    chmod -R u+w pdfjs
    patch -d pdfjs -p1 < Meta/CMake/vcpkg/overlay-ports/pdfjs/0001-ladybird-embed.patch
    substituteInPlace UI/cmake/ResourceFiles.cmake \
      --replace-fail 'if (NOT "''${VCPKG_INSTALLED_DIR}" STREQUAL "" AND NOT "''${VCPKG_TARGET_TRIPLET}" STREQUAL "")' 'if (TRUE)' \
      --replace-fail '"''${VCPKG_INSTALLED_DIR}/''${VCPKG_TARGET_TRIPLET}/share/pdfjs"' '"''${LADYBIRD_SOURCE_DIR}/pdfjs"'

    # Don't set absolute paths in RPATH
    substituteInPlace Meta/CMake/lagom_install_options.cmake \
      --replace-fail "\''${CMAKE_INSTALL_BINDIR}" "bin" \
      --replace-fail "\''${CMAKE_INSTALL_LIBDIR}" "lib"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace Services/RequestServer/main.cpp \
      --replace-fail '@NIX_CA_BUNDLE@' '${cacert}/etc/ssl/certs/ca-bundle.crt'
  '';

  preConfigure = ''
    # HSTS preload data is the only remaining downloaded data cache.
    mkdir -p build/Caches
    cmakeFlagsArray+=("-DLADYBIRD_CACHE_DIR=$PWD/build/Caches")

    mkdir build/Caches/HSTSPreload
    cp ${chromium-hsts-preload-list}/share/chromium-hsts-preload-list/transport_security_state_static.json build/Caches/HSTSPreload
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    cargo
    cmake
    gitMinimal
    ninja
    perl
    pkg-config
    python3
    rustPlatform.cargoSetupHook
    rustc
    qt6Packages.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ glslang ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    makeWrapper
    libicns
    rcodesign
  ];

  buildInputs = [
    curlFull
    brotli
    cpptrace
    fast-float
    ffmpeg
    fontconfig
    harfbuzz
    libavif
    angle # libEGL
    libGL
    libjpeg_turbo
    libpng
    libpsl
    libtommath
    libxml2
    libedit
    libwebp
    (mimalloc.overrideAttrs {
      # Ladybird uses heap APIs removed in mimalloc 3.
      version = "2.2.7";
      src = fetchFromGitHub {
        owner = "microsoft";
        repo = "mimalloc";
        tag = "v2.2.7";
        hash = "sha256-z9qMOTcGkURblZChXDGfQ58hrql52lG6EE1NQmxxuj0=";
      };
    })
    openssl
    qt6Packages.qtbase
    sdl3
    simdutf
    (skia.overrideAttrs (prev: {
      # Ladybird also uses Skia's color management API directly.
      gnFlags = prev.gnFlags ++ [
        "extra_cflags+=[\"-DSKCMS_DLL\"]"
      ];
      postInstall =
        (prev.postInstall or "")
        + lib.optionalString stdenv.hostPlatform.isDarwin ''
          # Ladybird's native font loader uses SkTypeface_Mac::MakeFromStream.
          install -Dm644 ../../src/ports/SkTypeface_mac_ct.h \
            $out/include/skia/src/ports/SkTypeface_mac_ct.h
          install -Dm644 ../../src/utils/mac/SkUniqueCFRef.h \
            $out/include/skia/src/utils/mac/SkUniqueCFRef.h
        '';
    }))
    wuffs
    woff2
    icu78
    simdjson
    sqlite
    zlib
    zmij
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libpulseaudio.dev
    glib
    libdrm
    qt6Packages.qtpositioning
    qt6Packages.qtwayland
    vulkan-headers
    vulkan-loader
    vulkan-memory-allocator
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_26
    (darwinMinVersionHook "14.0")
  ];

  cmakeFlags = [
    # Takes an enormous amount of resources, even with mold
    (lib.cmakeBool "ENABLE_LTO_FOR_RELEASE" false)
    # Disable network operations
    "-DENABLE_NETWORK_DOWNLOADS=OFF"
    # Ladybird requires icu 78, but without this flag the default icu
    # from other dependencies gets picked up instead.
    (lib.cmakeFeature "ICU_ROOT" (toString icu78.dev))
    # Upstream defaults to -Ctarget-cpu=native for Rust, which cc-wrapper
    # cannot strip; target a portable baseline instead.
    (lib.cmakeBool "ENABLE_CI_BASELINE_CPU" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "-DCMAKE_INSTALL_LIBEXECDIR=libexec"
  ];

  # ld: [...]/OESVertexArrayObject.cpp.o: undefined reference to symbol 'glIsVertexArrayOES'
  # ld: [...]/libGL.so.1: error adding symbols: DSO missing from command line
  # https://github.com/LadybirdBrowser/ladybird/issues/371#issuecomment-2616415434
  env.NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isLinux "-lGL " + "-lfontconfig";

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications $out/bin
    mv $out/bundle/Ladybird.app $out/Applications
    png2icns "$out/Applications/Ladybird.app/Contents/Resources/app_icon.icns" \
      ${finalAttrs.src}/UI/Icons/macos/app_icon.iconset/icon_{16x16,32x32,128x128,256x256,512x512,512x512@2x}.png
    makeWrapper "$out/Applications/Ladybird.app/Contents/MacOS/Ladybird" "$out/bin/Ladybird"
  '';

  # Sign the complete bundle after stripping and other fixups, preserving entitlements.
  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    rcodesign sign \
      --entitlements-xml-file ${finalAttrs.src}/Meta/Entitlements.plist \
      "$out/Applications/Ladybird.app"
  '';

  # Only Ladybird and WebContent need wrapped, if Qt is enabled.
  # On linux we end up wrapping some non-Qt apps, like headless-browser.
  dontWrapQtApps = stdenv.hostPlatform.isDarwin;

  passthru.tests = {
    nixosTest = nixosTests.ladybird;
  };

  passthru.updateScript =
    let
      updateSource = unstableGitUpdater {
        hardcodeZeroVersion = true;
      };

      updateCargoDeps = {
        command = [
          (lib.getExe' common-updater-scripts "update-source-version")
          "ladybird"
          "--ignore-same-version"
          "--source-key=cargoDeps.vendorStaging"
        ];
      };
    in
    _experimental-update-script-combinators.sequence [
      updateSource
      updateCargoDeps
    ];

  meta = {
    description = "Browser using the SerenityOS LibWeb engine with a Qt GUI";
    homepage = "https://ladybird.org";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      fgaz
      jk
      schembriaiden
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "Ladybird";
  };
})
