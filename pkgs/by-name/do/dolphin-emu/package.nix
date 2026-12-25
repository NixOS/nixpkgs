{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,

  # nativeBuildInputs
  cmake,
  pkg-config,
  qt6,
  wrapGAppsHook3,
  # slippi-only
  rustPlatform,
  cargo,
  rustc,
  # darwin-only
  re-plistbuddy,
  darwin,

  # buildInputs
  bzip2,
  cubeb,
  curl,
  enet,
  ffmpeg,
  fmt,
  glslang,
  gtest,
  hidapi,
  libxdmcp,
  libpulseaudio,
  libspng,
  libusb1,
  lz4,
  lzo,
  miniupnpc,
  minizip-ng,
  openal,
  pugixml,
  sdl3,
  sfml,
  xxhash,
  xz,
  zlib-ng,
  # linux-only
  alsa-lib,
  bluez,
  libGL,
  libxext,
  libxrandr,
  libevdev,
  udev,
  vulkan-loader,
  # darwin-only
  moltenvk,

  # passthru
  testers,
  nix-update-script,
  xvfb-run,

  dolphinVariant ? "normal",
}:

let
  variantTable = {
    "normal" = finalAttrs: {
      pname = "dolphin-emu";
      version = "2609b"; # Please backport to stable for netplay compat
      updateScriptArgs = [
        "--version-regex"
        "^([0-9]{4}[a-z]*)$"
      ];

      src = fetchFromGitHub {
        owner = "dolphin-emu";
        repo = "dolphin";
        tag = finalAttrs.version;
        hash = "sha256-7e9wjc0+B25qDKzILz18z0cMMdUczRUDvsh8mKLAM2c=";
        fetchSubmodules = true;
        leaveDotGit = true;
        postFetch = ''
          pushd $out
          git rev-parse HEAD 2>/dev/null >$out/COMMIT
          find $out -name .git -print0 | xargs -0 rm -rf
          popd
        '';
      };

      darwinAppName = "Dolphin";

      patches = [ ];

      versionTestAttrs = {
        command = "${lib.getExe xvfb-run} dolphin-emu --version";
        version = finalAttrs.version;
      };

      meta = {
        homepage = "https://dolphin-emu.org";
        description = "Gamecube/Wii/Triforce emulator for x86_64 and ARMv8";
        mainProgram = if stdenv.hostPlatform.isDarwin then "Dolphin" else "dolphin-emu";
        branch = "master";
        license = lib.licenses.gpl2Plus;
        platforms = lib.platforms.unix;
        maintainers = with lib.maintainers; [ pbsds ];
      };
    };

    "primehack" = finalAttrs: {
      pname = "dolphin-emu-primehack";
      version = "1.0.9";

      src = fetchFromGitHub {
        owner = "shiiion";
        repo = "dolphin";
        tag = finalAttrs.version;
        hash = "sha256-SLTsDHDhBa1d5XOxQRNKBiBpIIntir9D4rhQtQz4w44=";
        fetchSubmodules = true;
        leaveDotGit = true;
        postFetch = ''
          pushd $out
          git rev-parse HEAD 2>/dev/null >$out/COMMIT
          find $out -name .git -print0 | xargs -0 rm -rf
          popd
        '';
      };

      patches = [
        (fetchpatch {
          name = "fmt12.patch"; # https://github.com/dolphin-emu/dolphin/pull/14694
          url = "https://github.com/dolphin-emu/dolphin/commit/8328469f5e48ba455d97ad15ebb9289170a662aa.patch";
          hash = "sha256-Ua5UVOczVtovhJ2g9UdSq93jXEeP968wlaXBWaYwi/s=";
        })

        # Rename everything that would collide with dolphin-emu
        ./primehack-rename-files.patch
      ];

      darwinAppName = "PrimeHack";

      versionTestAttrs = {
        command = "dolphin-emu-primehack-nogui --version";
        version = "PrimeHack";
      };

      meta = {
        homepage = "https://github.com/shiiion/dolphin";
        changelog = "https://github.com/shiiion/dolphin/releases/tag/${finalAttrs.version}";
        description = "Dolphin fork with Metroid Prime Trilogy mouse and keyboard controls";
        mainProgram = if stdenv.hostPlatform.isDarwin then "PrimeHack" else "dolphin-emu-primehack";
        maintainers = with lib.maintainers; [ mistyttm ];
        teams = with lib.teams; [ gaming ];
      };
    };

    "slippi" = finalAttrs: {
      pname = "dolphin-emu-slippi";
      # Keep in step with upstream: Slippi matchmaking refuses outdated clients.
      version = "4.0.0-mainline-beta.21";

      src = fetchFromGitHub {
        owner = "project-slippi";
        repo = "dolphin";
        tag = "v${finalAttrs.version}";
        hash = "sha256-8Ga9uUdyzeDGNTBz6QnFcg4x5Jtg/20zcrEXvWFig+E=";
        fetchSubmodules = true;
        leaveDotGit = true;
        postFetch = ''
          pushd $out
          git rev-parse HEAD 2>/dev/null >$out/COMMIT
          find $out -name .git -print0 | xargs -0 rm -rf
          popd
        '';
      };

      patches = [
        # Read Sys from the install's datadir rather than ~/.config/SlippiOnline/Sys,
        # which only their AppImage populates.
        ./slippi-sys-dir.patch
      ];

      darwinAppName = "Slippi_Dolphin";

      versionTestAttrs = {
        command =
          if stdenv.hostPlatform.isDarwin then
            "Slippi_Dolphin --version"
          else
            "${lib.getExe xvfb-run} slippi-dolphin --version";
        version = finalAttrs.version;
      };

      meta = {
        homepage = "https://slippi.gg";
        changelog = "https://github.com/project-slippi/dolphin/releases/tag/v${finalAttrs.version}";
        description = "Dolphin fork for Super Smash Bros. Melee with rollback netplay and replay recording";
        longDescription = ''
          The mainline-based Slippi Dolphin, still in beta upstream. slippi-launcher
          runs it for Slippi Online when its Dolphin beta setting is on; otherwise it
          uses the Ishiiruka-based Dolphin (slippi-ishiiruka on Linux), which also
          provides replay playback.
        '';
        mainProgram = if stdenv.hostPlatform.isDarwin then "Slippi_Dolphin" else "slippi-dolphin";
        license = lib.licenses.gpl2Plus;
        platforms = lib.platforms.linux ++ lib.platforms.darwin;
        maintainers = with lib.maintainers; [ mistyttm ];
        teams = with lib.teams; [ gaming ];
      };
    };
  };

  isPrimehack = dolphinVariant == "primehack";
  isSlippi = dolphinVariant == "slippi";
in
stdenv.mkDerivation (
  finalAttrs:
  let
    variantInfo = variantTable.${dolphinVariant} finalAttrs;
  in
  {
    __structuredAttrs = true;

    inherit (variantInfo)
      pname
      version
      src
      meta
      patches
      ;

    postPatch = ''
      # use PlistBuddy from PATH
      substituteInPlace CMake/DolphinInjectVersionInfo.cmake \
        --replace-fail "/usr/libexec/PlistBuddy" "PlistBuddy"
    ''
    + lib.optionalString isPrimehack ''
      # the NSView type from AppKit is not being found
      substituteInPlace Source/Core/InputCommon/ControllerInterface/Quartz/QuartzKeyboardAndMouse.h --replace-fail \
        '#include <QuartzCore/QuartzCore.h>' \
        $'#include <QuartzCore/QuartzCore.h>\n#include <AppKit/AppKit.h>'
    ''
    + lib.optionalString isSlippi ''
      # slippi-launcher's system-dolphin.patch assumes this user dir; update both together.
      grep -q '"slippi-dolphin/netplay-beta"' Source/Core/Common/CommonPaths.h \
        || { echo "NETPLAY_USER_DIR changed; update slippi-launcher's system-dolphin.patch" >&2; exit 1; }

      # Prebuilt binary the fork's CMake prefers over USE_BUNDLED_MOLTENVK; use nixpkgs' moltenvk.
      rm Externals/MoltenVK/libMoltenVK.dylib
    '';

    strictDeps = true;

    nativeBuildInputs = [
      cmake
      pkg-config
      qt6.wrapQtAppsHook
      wrapGAppsHook3
    ]
    ++ lib.optionals isSlippi [
      cargo
      rustc
      rustPlatform.cargoSetupHook
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      re-plistbuddy # for plutil as well
    ]
    ++ lib.optionals (stdenv.hostPlatform.isDarwin && isSlippi) [
      # Re-sign after install_name_tool edits in postInstall.
      darwin.autoSignDarwinBinariesHook
    ];

    buildInputs = [
      bzip2
      cubeb
      curl
      enet
      ffmpeg
      fmt
      glslang
      gtest
      hidapi
      libxdmcp
      libpulseaudio
      libspng
      libusb1
      lz4
      lzo
      #mbedtls_2 # Use vendored, as using nixpkgs' would mark the package unsafe
      miniupnpc
      minizip-ng
      openal
      pugixml
      qt6.qtbase
      qt6.qtsvg
      sdl3
      sfml
      xxhash
      xz
      zlib-ng
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      alsa-lib
      bluez
      libGL
      libxext
      libxrandr
      libevdev
      # FIXME: Vendored version is newer than mgba's stable release, remove the comment on next mgba's version
      #mgba # Derivation doesn't support Darwin
      udev
      vulkan-loader
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      moltenvk
    ];

    cmakeFlags = [
      (lib.cmakeFeature "DISTRIBUTOR" "NixOS")
      (lib.cmakeFeature "DOLPHIN_WC_DESCRIBE" finalAttrs.version)
      (lib.cmakeFeature "DOLPHIN_WC_BRANCH" (if isSlippi then "slippi" else "master"))
      # CMake 4 dropped support of versions lower than 3.5,
      # versions lower than 3.10 are deprecated.
      (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
    ]
    ++ lib.optionals isSlippi [
      # Keep Sys and friends apart from dolphin-emu's share/dolphin-emu.
      (lib.cmakeFeature "datadir" "${placeholder "out"}/share/slippi-dolphin")
      # The fork predates dolphin's fmt 12 fixes; use the fmt it pins.
      (lib.cmakeFeature "USE_SYSTEM_FMT" "OFF")
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      (lib.cmakeBool "OSX_USE_DEFAULT_SEARCH_PATH" true)
      (lib.cmakeBool "USE_BUNDLED_MOLTENVK" false)
      (lib.cmakeBool "MACOS_CODE_SIGNING" false)
      # Bundles the application folder into a standalone executable, so we cannot devendor libraries
      (lib.cmakeBool "SKIP_POSTPROCESS_BUNDLE" true)
      # Needs xcode so compilation fails with it enabled. We would want the version to be fixed anyways.
      # Note: The updater isn't available on linux, so we don't need to disable it there.
      (lib.cmakeBool "ENABLE_AUTOUPDATE" false)
    ];
    preConfigure = ''
      appendToVar cmakeFlags "-DDOLPHIN_WC_REVISION=$(cat COMMIT)"
      rm COMMIT
    '';

    doInstallCheck = true;

    postInstall =
      lib.optionalString (stdenv.hostPlatform.isLinux && !isSlippi) ''
        install -Dm644 $src/Data/51-usb-device.rules $out/etc/udev/rules.d/51-usb-device.rules
      ''
      # Rename everything that would collide with dolphin-emu.
      # The udev rules are dolphin-emu's, so they are left out here.
      + lib.optionalString (stdenv.hostPlatform.isLinux && isSlippi) ''
        # Built by corrosion but not installed by upstream's CMake.
        install -Dm755 Source/Core/libslippi_rust_extensions.so -t $out/lib
        # Static libs installed by the bundled open-vcdiff.
        rm $out/lib/libvcd*.a

        mv $out/bin/dolphin-emu $out/bin/slippi-dolphin
        mv $out/bin/dolphin-emu-nogui $out/bin/slippi-dolphin-nogui

        rm $out/share/applications/dolphin-emu.desktop
        install -Dm644 $src/Data/slippi-dolphin.desktop $out/share/applications/slippi-dolphin.desktop
        substituteInPlace $out/share/applications/slippi-dolphin.desktop \
          --replace-fail "Icon=dolphin-emu" "Icon=slippi-dolphin" \
          --replace-fail "Exec=dolphin-emu" "Exec=slippi-dolphin"

        for f in $out/share/icons/hicolor/*/apps/dolphin-emu.* $out/share/man/man6/dolphin-emu*.6; do
          name=$(basename "$f")
          mv "$f" "$(dirname "$f")/slippi-dolphin''${name#dolphin-emu}"
        done
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        # Only gets installed automatically if the standalone executable is used
        appName=${variantInfo.darwinAppName}
        mkdir -p $out/Applications
        cp -r ./Binaries/$appName.app $out/Applications
        ln -s $out/Applications/$appName.app/Contents/MacOS/$appName $out/bin/$appName
      ''
      + lib.optionalString (stdenv.hostPlatform.isDarwin && isSlippi) ''
        # Static libs installed by the bundled open-vcdiff.
        rm -f $out/lib/libvcd*.a

        # Upstream relies on bundle post-processing (SKIP_POSTPROCESS_BUNDLE, above) to put
        # the Rust extensions in the bundle; do it by hand.
        app=$out/Applications/$appName.app
        exe=$app/Contents/MacOS/$appName
        lib=libslippi_rust_extensions.dylib
        install -Dm755 Source/Core/$lib -t $app/Contents/Frameworks
        install_name_tool -id @rpath/$lib $app/Contents/Frameworks/$lib
        old=$(otool -L $exe | awk -v lib=$lib '$1 ~ lib { print $1 }')
        if [[ "$old" != "@rpath/$lib" ]]; then
          install_name_tool -change "$old" @rpath/$lib $exe
        fi
        for rpath in $(otool -l $exe | awk '$1 == "path" { print $2 }'); do
          if [[ "$rpath" == "$NIX_BUILD_TOP"* ]]; then
            install_name_tool -delete_rpath "$rpath" $exe
          fi
        done
        if ! otool -l $exe | grep -q "path @executable_path/../Frameworks "; then
          install_name_tool -add_rpath @executable_path/../Frameworks $exe
        fi
      '';

    dontWrapGApps = true;

    qtWrapperArgs = lib.optionals stdenv.hostPlatform.isLinux [
      "--prefix"
      "LD_LIBRARY_PATH"
      ":"
      (lib.makeLibraryPath [ vulkan-loader ])
    ];

    preFixup = ''
      qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
    '';

    passthru = {
      tests = {
        version = testers.testVersion {
          package = finalAttrs.finalPackage;
          inherit (variantInfo.versionTestAttrs) command version;
        };

      };
      updateScript = nix-update-script (
        lib.optionalAttrs (variantInfo ? updateScriptArgs) {
          extraArgs = variantInfo.updateScriptArgs;
        }
      );
    };
  }
  // lib.optionalAttrs isSlippi {
    cargoRoot = "Externals/SlippiRustExtensions";
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname version src;
      sourceRoot = "${finalAttrs.src.name}/${finalAttrs.cargoRoot}";
      hash = "sha256-uhNOvB8CHgrJqxjkEr93U3Dbo/ShcQ6G8Ysb/jp6K+w=";
    };
  }
)
