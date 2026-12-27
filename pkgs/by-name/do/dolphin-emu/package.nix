{
  lib,
  stdenv,

  # nativeBuildInputs
  cmake,
  pkg-config,
  qt6,
  wrapGAppsHook3,
  # darwin-only
  re-plistbuddy,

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

  callPackage,
  fetchFromGitHub,

  dolphinVariant ? "normal",
}:

let
  # Fetches a Dolphin source tree, recording the commit hash in COMMIT
  # (consumed in preConfigure) before stripping .git for reproducibility.
  fetchDolphinSrc =
    args:
    fetchFromGitHub (
      {
        fetchSubmodules = true;
        leaveDotGit = true;
        postFetch = ''
          pushd $out
          git rev-parse HEAD 2>/dev/null >$out/COMMIT
          find $out -name .git -print0 | xargs -0 rm -rf
          popd
        '';
      }
      // args
    );

  # Each directory in ./variants is a variant, selected by its name.
  variantFile = ./variants + "/${dolphinVariant}/package.nix";
  mkVariant =
    assert lib.assertMsg (builtins.pathExists variantFile)
      "dolphin-emu: unknown variant '${dolphinVariant}'";
    callPackage variantFile { inherit fetchDolphinSrc; };
in
stdenv.mkDerivation (
  finalAttrs:
  let
    variantInfo = mkVariant finalAttrs;
  in
  {
    __structuredAttrs = true;

    inherit (variantInfo)
      pname
      version
      src
      ;

    patches = variantInfo.patches or [ ];

    postPatch = ''
      # use PlistBuddy from PATH
      substituteInPlace CMake/DolphinInjectVersionInfo.cmake \
        --replace-fail "/usr/libexec/PlistBuddy" "PlistBuddy"
    ''
    + variantInfo.extraPostPatch or "";

    strictDeps = true;

    nativeBuildInputs = [
      cmake
      pkg-config
      qt6.wrapQtAppsHook
      wrapGAppsHook3
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      re-plistbuddy # for plutil as well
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
      (lib.cmakeFeature "DOLPHIN_WC_BRANCH" "master")
      # CMake 4 dropped support of versions lower than 3.5,
      # versions lower than 3.10 are deprecated.
      (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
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
      lib.optionalString stdenv.hostPlatform.isLinux ''
        install -Dm644 $src/Data/51-usb-device.rules $out/etc/udev/rules.d/51-usb-device.rules
      ''
      + lib.optionalString (stdenv.hostPlatform.isLinux && !isPrimehack) ''
        install -Dm644 -t $out/share/metainfo Flatpak/org.DolphinEmu.dolphin-emu.metainfo.xml
        substituteInPlace $out/share/metainfo/org.DolphinEmu.dolphin-emu.metainfo.xml \
          --replace-fail '<release version="${finalAttrs.version}" date="1980-01-01"/>' ""
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        # Only gets installed automatically if the standalone executable is used
        appName=${variantInfo.darwinAppName}
        mkdir -p $out/Applications
        cp -r ./Binaries/$appName.app $out/Applications
        ln -s $out/Applications/$appName.app/Contents/MacOS/$appName $out/bin/$appName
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

    meta = {
      license = lib.licenses.gpl2Plus;
      platforms = lib.platforms.unix;
      teams = with lib.teams; [ gaming ];
    }
    // variantInfo.meta;
  }
)
