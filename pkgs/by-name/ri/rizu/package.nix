{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  makeWrapper,
  coreutils,
  cacert,
  makeDesktopItem,
  copyDesktopItems,
  desktopToDarwinBundle,
  love,
  sdl3,
  harfbuzz,
  openal,
  luajit,
  imagemagick,
  ffmpeg,
  zlib,
  libbass,
  libbass_fx,
  libbassmix,
  libbassopus,
  discord-rpc,
  fftw,
  libiconvReal,
  rtmidi,
  sqlite,
  p7zip,
  sse2neon,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rizu";
  version = "0-unstable-2026-11-02";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "semyon422";
    repo = "rizu";
    # to get the commit hash of the latest version:
    # download https://dl.rizu.su/rizu.zip and extract version.lua from the bundled .love file
    rev = "cf4603379dcab949d3510b8c31d1d3e421df6ec0";
    fetchSubmodules = true;
    postCheckout = "git -C $out show -s --format=%ct HEAD > $out/.gitdate";
    hash = "sha256-/QaXIXrSNMKIm5zb2XwobseptTHI0ncrldVIvzXgcqg=";
  };

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
    imagemagick
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin desktopToDarwinBundle;

  patches = [
    # Keep game assets read-only and write user data to the LÖVE save directory.
    ./writable-userdata.patch

    # do not change LD_LIBRARY_PATH, LUA_PATH, and LUA_CPATH
    ./keep-search-path.patch
  ];

  postPatch = ''
    substituteInPlace version.lua \
      --replace-fail 'commit = ""' 'commit = "${finalAttrs.src.rev}"' \
      --replace-fail 'date = ""' "date = \"$(date -u -d @$(cat .gitdate))\""

    cp ${finalAttrs.passthru.urls} sphere/persistence/ConfigModel/urls.lua

    substituteInPlace rizu/config/Settings.lua \
      --replace-fail 'config:setDefaultBoolean(m.auto_update, true)' \
        'config:setDefaultBoolean(m.auto_update, false)'

    substituteInPlace rizu/net/NetworkService{,_test}.lua \
      --replace-fail '"resources/certs/cacert.pem"' '"${cacert}/etc/ssl/certs/ca-bundle.crt"'
  '';

  # The upstream Makefile manages server deployment rather than building the game.
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    phome=$out/share/rizu
    mkdir -p $phome

    find -type f \( -name '*.c' -o -name '*.lua' -o -name '*.sql' \) -exec cp -a --parents {} $phome \;
    # This Markdown file is loaded at startup, alongside the Lua modules.
    cp --parents rizu/ai/SystemPrompt.md $phome
    cp -a resources $phome
    cp -a userdata $out/share/rizu-userdata

    makeWrapper ${lib.getExe finalAttrs.passthru.love} $out/bin/rizu \
      --add-flags $phome \
      --add-flags --fused \
      --set RIZU_DISABLE_UPDATE 1 \
      --prefix PATH : "${
        lib.makeBinPath [
          coreutils
          ffmpeg
        ]
      }" \
      --prefix LUA_PATH ";" "$phome/?.lua;$phome/?/init.lua;$phome/aqua/?.lua;$phome/aqua/?/init.lua;${
        lib.concatMapStringsSep ";" luajit.pkgs.getLuaPath finalAttrs.passthru.luaModules
      }" \
      --prefix LUA_CPATH ";" "${
        lib.concatMapStringsSep ";" luajit.pkgs.getLuaCPath finalAttrs.passthru.luaModules
      };${finalAttrs.passthru.video}/lib/?.so;${finalAttrs.passthru.lovemidi}/lib/?${stdenv.hostPlatform.extensions.sharedLibrary}" \
      --suffix ${
        if stdenv.hostPlatform.isDarwin then "DYLD_FALLBACK_LIBRARY_PATH" else "LD_LIBRARY_PATH"
      } : "${
        # https://github.com/semyon422/rizu/tree/110f01ef82bc3f137433bab98fac505ee8fd9dca/bin/linux64
        lib.makeLibraryPath [
          zlib
          libbass
          libbass_fx
          libbassmix
          libbassopus
          discord-rpc
          fftw
          libiconvReal
          rtmidi
          sqlite
          finalAttrs.passthru.minacalc
          finalAttrs.passthru.lovemidi
          finalAttrs.passthru.lib7z
          finalAttrs.passthru.needle
          finalAttrs.passthru.video
        ]
      }" \
      --run '
        ${
          if stdenv.hostPlatform.isDarwin then
            ''rizu_data="$HOME/Library/Application Support/rizu"''
          else
            ''rizu_data="''${XDG_DATA_HOME:-$HOME/.local/share}/rizu"''
        }
        if [ ! -d "$rizu_data/userdata" ]; then
          mkdir -p "$rizu_data" || exit 1
          cp -r '$out/share/rizu-userdata' "$rizu_data/userdata" || exit 1
          chmod -R u+w "$rizu_data/userdata" || exit 1
        fi
        cd "$rizu_data" || exit 1
      '

    mkdir -p $out/share/icons/hicolor/512x512/apps
    ln -s $phome/resources/logo.png $out/share/icons/hicolor/512x512/apps/rizu.png
    for size in 16 32 48 64 128 256; do
      dir=$out/share/icons/hicolor/''${size}x$size/apps
      mkdir -p "$dir"
      magick $phome/resources/logo.png -resize ''${size}x$size "$dir/rizu.png"
    done

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "rizu";
      desktopName = "Rizu";
      comment = finalAttrs.meta.description;
      exec = "rizu %U";
      icon = "rizu";
      categories = [ "Game" ];
    })
  ];

  passthru = {
    # Rizu uses filesystem and graphics APIs from LÖVE 12 nightly builds.
    # Remove when LOVE 12 is released and is packaged in nixpkgs.
    love =
      (love.override {
        inherit luajit;
        SDL2 = sdl3;
        withLuajit = true;
      }).overrideAttrs
        (oldAttrs: {
          version = "11.5-unstable-2026-10-29";

          src = fetchFromGitHub {
            owner = "love2d";
            repo = "love";
            rev = "f50dadd5cede6c5a4db4f7623ca43c15a8ca888a";
            hash = "sha256-CWtwrHk6d9l0KBPtxRtAcWRm20B4lbKWphoZKNXqzks=";
          };

          postPatch =
            (oldAttrs.postPatch or "")
            + lib.optionalString stdenv.hostPlatform.isDarwin ''
              # https://github.com/love2d/love/issues/2354
              echo 'target_compile_options(love_graphics_metal PRIVATE -fobjc-arc)' >> CMakeLists.txt
            '';

          buildInputs = oldAttrs.buildInputs ++ [
            harfbuzz
            zlib
          ];

          # Apple's OpenAL framework lacks the OpenAL Soft extension headers
          cmakeFlags =
            oldAttrs.cmakeFlags
            ++ lib.optionals stdenv.hostPlatform.isDarwin [
              (lib.cmakeFeature "OPENAL_INCLUDE_DIR" "${lib.getDev openal}/include/AL")
              (lib.cmakeFeature "OPENAL_LIBRARY" "${lib.getLib openal}/lib/libopenal.dylib")
            ];

          # LÖVE 12 provides a Linux install target and a versioned library name.
          installPhase =
            if stdenv.hostPlatform.isLinux then
              ''
                runHook preInstall

                cmake --install .

                runHook postInstall
              ''
            else
              oldAttrs.installPhase;
        });

    luaModules = luajit.pkgs.requiredLuaModules (
      with luajit.pkgs;
      [
        luasocket
        luaossl
        luasec
        bcrypt
        md5
        utf8
        lsqlite3
        etlua
        luacov
        luacov-reporter-lcov
        nginx-lua-prometheus
        enet
      ]
    );

    needle = stdenv.mkDerivation {
      pname = "rizu-needle";
      inherit (finalAttrs) version;
      src = "${finalAttrs.src}/aqua/ai/needle/src";

      buildPhase = ''
        runHook preBuild

        $CC -std=c11 -shared -fPIC -fvisibility=hidden -DNEEDLE_RUNTIME_BUILD \
          needle_runtime.c needle_tokenizer.c needle_kernels.c -lm \
          -o libneedle_runtime${stdenv.hostPlatform.extensions.sharedLibrary}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        install -Dm755 libneedle_runtime${stdenv.hostPlatform.extensions.sharedLibrary} \
          $out/lib/libneedle_runtime${stdenv.hostPlatform.extensions.sharedLibrary}

        runHook postInstall
      '';

      meta = {
        platforms = lib.platforms.unix;
        inherit (finalAttrs.meta) maintainers license;
      };
    };

    lib7z = stdenv.mkDerivation {
      pname = "rizu-lib7z";
      version = finalAttrs.version;

      src = fetchurl {
        url = "https://www.7-zip.org/a/lzma2600.7z";
        hash = "sha256-a30MjtGmcRLVM35FMuzcuf0uq4sfa7VBmfm2pie1Bsw=";
        meta.license = lib.licenses.publicDomain;
      };

      nativeBuildInputs = [ p7zip ];
      unpackCmd = "7z x $curSrc C && cp ${finalAttrs.src}/aqua/7z.c C/7z.c";

      buildPhase = ''
        runHook preBuild

        # https://github.com/semyon422/aqua/blob/20b8a7d9f582b7b7a5da22646676303df561320b/7z.c#L11-L15
        $CC ${lib.optionalString stdenv.hostPlatform.isLinux "-D_GNU_SOURCE "}-shared -fPIC \
          -o lib7z.${if stdenv.hostPlatform.isDarwin then "dylib" else "so"} 7z.c

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        lib=lib7z.${if stdenv.hostPlatform.isDarwin then "dylib" else "so"}
        install -Dm644 $lib $out/lib/$lib

        runHook postInstall
      '';

      meta = {
        platforms = lib.platforms.unix;
        inherit (finalAttrs.meta) maintainers license;
      };
    };

    video = stdenv.mkDerivation {
      pname = "rizu-video";
      version = finalAttrs.version;

      src = "${finalAttrs.src}/aqua/video.c";
      unpackCmd = "mkdir source && cp $curSrc source/video.c";

      buildInputs = [
        ffmpeg
        luajit
      ];

      buildPhase = ''
        runHook preBuild

        # https://github.com/semyon422/aqua/blob/20b8a7d9f582b7b7a5da22646676303df561320b/video.c#L3
        $CC -fPIC -shared -o video.so video.c \
          -lavformat -lavcodec -lswscale -lavutil -lluajit-5.1 -lm

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out/lib
        cp video.so $out/lib

        runHook postInstall
      '';

      meta = {
        platforms = lib.platforms.unix;
        inherit (finalAttrs.meta) maintainers license;
      };
    };

    minacalc = stdenv.mkDerivation {
      pname = "minacalc";
      version = "0-unstable-2025-07-06";

      src = fetchFromGitHub {
        owner = "Nimue-lua";
        repo = "minacalc-standalone";
        rev = "ffff66ace74fc77c779a0f1f0cca62740dd90a60";
        hash = "sha256-/G2pPrX2qnSUd7DqE47ln2E9lEjYKV5rImjapCrUuno=";
      };

      # https://github.com/Nimue-lua/minacalc-standalone/blob/ffff66ace74fc77c779a0f1f0cca62740dd90a60/MinaCalc/PatternModHelpers.h#L6-L11
      buildInputs = lib.optional stdenv.hostPlatform.isAarch64 sse2neon;

      buildPhase = ''
        runHook preBuild

        $CXX -DSTANDALONE_CALC -std=c++20 -shared -fPIC \
          MinaCalc/MinaCalc.cpp API.cpp -lm \
          -o libminacalc${stdenv.hostPlatform.extensions.sharedLibrary}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        lib=libminacalc${stdenv.hostPlatform.extensions.sharedLibrary}
        install -Dm644 $lib $out/lib/$lib

        runHook postInstall
      '';

      meta = {
        description = "Standalone version of MinaCalc along with a C API for easy access and bindings";
        homepage = "https://github.com/Nimue-lua/minacalc-standalone";
        # https://github.com/kangalio/minacalc-standalone/blob/38687d1fc43994652e9808eae4e9d63b167bc27b/LICENSE.txt
        license = lib.licenses.mit;
        inherit (finalAttrs.meta) maintainers;
        platforms = lib.platforms.unix;
      };
    };

    lovemidi = stdenv.mkDerivation {
      pname = "lovemidi";
      version = "0-unstable-2024-02-26";

      src = fetchFromGitHub {
        owner = "SiENcE";
        repo = "lovemidi";
        rev = "9c4e2a17c7abc3a8eaf068d24c85cc4ab87f30cf";
        hash = "sha256-Cw1j7aDY8PA/HFv6xYI4XJFSDr1qVYkHU6o56JUZ+k4=";
      };

      postPatch = ''
        substituteInPlace src/luamidi.cpp --replace-fail '#include "RtMidi.h"' '#include <rtmidi/RtMidi.h>'
      '';

      buildInputs = [
        rtmidi
        luajit
      ];

      buildPhase = ''
        runHook preBuild

        $CXX -DluaL_reg=luaL_Reg -shared -fPIC src/luamidi.cpp -lluajit-5.1 -lrtmidi \
          -o luamidi.${if stdenv.hostPlatform.isDarwin then "0.1.dylib" else "so.0.1"}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        lib=luamidi${stdenv.hostPlatform.extensions.sharedLibrary}
        lib_v=luamidi.${if stdenv.hostPlatform.isDarwin then "0.1.dylib" else "so.0.1"}
        install -Dm644 $lib_v $out/lib/$lib_v
        ln -s $out/lib/$lib_v $out/lib/$lib
        install -Dm644 README.md $out/share/doc/lovemidi/README.md

        runHook postInstall
      '';

      meta = {
        description = "Give LÖVE a midi i/o interface; based on luamidi and rtmidi";
        homepage = "https://github.com/jdeeny/lovemidi";
        license = lib.licenses.mit; # Declared in README.md.
        platforms = lib.platforms.unix;
        inherit (finalAttrs.meta) maintainers;
      };
    };

    urls = ./urls.lua;

    updateScript = ./update.sh;
  };

  meta = {
    description = "Open-source rhythm game";
    homepage = "https://rizu.su";
    downloadPage = "https://rizu.su/download";
    license = with lib.licenses; [
      gpl3Only
      # the repo contains some 3rd party code with different licenses
      mit
      free # some 3rd party codes have broken upstream link and missing license files
    ];
    maintainers = with lib.maintainers; [ ulysseszhan ];
    # MinaCalc requires either x86 SSE or AArch64 NEON, and BASS has prebuilt binaries.
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "rizu";
  };
})
