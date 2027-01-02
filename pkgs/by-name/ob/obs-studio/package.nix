{
  uthash,
  lib,
  stdenv,
  runCommand,
  ninja,
  nv-codec-headers-12,
  fetchFromGitHub,
  fetchurl,
  autoAddDriverRunpath,
  # Deprecated: OBS's libraries and modules now always find the driver's
  # libraries (CUDA, NVENC).
  cudaSupport ? null,
  cmake,
  fdk_aac,
  ffmpeg,
  jansson,
  jackSupport ? stdenv.hostPlatform.isLinux,
  libjack2,
  libxkbcommon,
  qt6,
  speex,
  libv4l,
  x264,
  curl,
  wayland,
  pkg-config,
  vlcSupport ? stdenv.hostPlatform.isLinux,
  libvlc,
  libGL,
  mbedtls,
  wrapGAppsHook3,
  scriptingSupport ? true,
  luajit,
  swig,
  python3,
  alsaSupport ? stdenv.hostPlatform.isLinux,
  alsa-lib,
  pulseaudioSupport ? stdenv.hostPlatform.isLinux,
  libpulseaudio,
  browserSupport ? (lib.importJSON ./cef.json).systems ? ${stdenv.hostPlatform.system},
  cef-binary,
  pciutils,
  pipewireSupport ? stdenv.hostPlatform.isLinux,
  withFdk ? true,
  pipewire,
  libdrm,
  librist,
  cjson,
  libva,
  srt,
  nlohmann_json,
  websocketpp,
  asio,
  ajaSupport ? stdenv.hostPlatform.isLinux,
  libajantv2,
  decklinkSupport ? false,
  webrtcSupport ? true,
  blackmagic-desktop-video,
  libdatachannel,
  libvpl,
  qrcodegencpp,
  simde,
  kdePackages,
  apple-sdk_26,
  darwinMinVersionHook,
  swift,
  rnnoise,
  freetype,
  libiconv,
  lndir,
  makeBinaryWrapper,
  darwin,
  nixosTests,
  wrapOBS,
  obs-studio-plugins,
}:

let
  inherit (lib) optional optionals;
  inherit (stdenv.hostPlatform) isDarwin isLinux;

  # The CEF builds that OBS's CMakePresets.json pins, which update.sh follows.
  cefInfo = lib.importJSON ./cef.json;
  cefSystem =
    cefInfo.systems.${stdenv.hostPlatform.system}
      or (throw "Unsupported system ${stdenv.hostPlatform.system}");
  cefSrc = fetchurl {
    url = "https://cdn-fastly.obsproject.com/downloads/cef_binary_${cefInfo.version}_${cefSystem.name}_v${toString cefSystem.revision}.tar.xz";
    inherit (cefSystem) hash;
  };

  cef =
    if isDarwin then
      # Its files are at the top of the archive, with the AppleDouble files (._*)
      # of macOS's tar, which would break the framework's sealed resources.
      runCommand "obs-studio-cef-${cefInfo.version}" { passthru.buildType = "Release"; } ''
        mkdir $out
        tar -xf ${cefSrc} -C $out --exclude='._*'
      ''
    else
      (cef-binary.override { withAngleLibs = true; }).overrideAttrs {
        inherit (cefInfo) version;
        src = cefSrc;
      };

  # Libraries that OBS opens at runtime: libGL (libobs-opengl), libvlc
  # (vlc-video, through libobs) and the DeckLink API (decklink).
  runtimeLibraries = [
    libGL
  ]
  ++ optional vlcSupport libvlc
  ++ optional decklinkSupport blackmagic-desktop-video;
in
stdenv.mkDerivation (finalAttrs: {
  pname =
    lib.warnIf (cudaSupport != null)
      "obs-studio: cudaSupport is deprecated and does nothing, OBS always finds the driver's libraries"
      "obs-studio";
  version = "33.0.3";

  src = fetchFromGitHub {
    owner = "obsproject";
    repo = "obs-studio";
    tag = finalAttrs.version;
    hash = "sha256-171bpL3Mn/3RFqu1ATE+3u8xoVHqhCPQYM9HdqWv5OY=";
    fetchSubmodules = true;
  };

  strictDeps = true;
  __structuredAttrs = true;

  separateDebugInfo = isLinux;

  # Build with Ninja instead of Xcode: without its Xcode, SDK and buildspec
  # checks, and with what Xcode would set up (ARC, modules, Swift's bridging
  # header, the bundle's rpaths and install names, GNU extensions for the SDK's
  # modules).
  patches = optional isDarwin ./darwin-ninja.patch;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ]
  ++ optionals isLinux [
    autoAddDriverRunpath
    wrapGAppsHook3
    kdePackages.extra-cmake-modules
  ]
  ++ optionals isDarwin [
    swift
    lndir
    makeBinaryWrapper
    darwin.autoSignDarwinBinariesHook
  ]
  # Python's interpreter for SWIG's bindings, and its headers and library below
  ++ optionals scriptingSupport ([ swig ] ++ optional isLinux python3);

  buildInputs = [
    curl
    ffmpeg
    jansson
    qt6.qtbase
    qt6.qtsvg
    speex
    x264
    mbedtls
    librist
    cjson
    srt
    nlohmann_json
    websocketpp
    asio
    qrcodegencpp
    rnnoise
    uthash
  ]
  ++ optionals isLinux [
    libv4l
    libxkbcommon
    wayland
    pciutils
    libva
    qt6.qtwayland
    libvpl
    nv-codec-headers-12
  ]
  ++ optionals isDarwin [
    # OBS wants at least the macOS 26.5 SDK, and runs on macOS 13 and later.
    apple-sdk_26
    (darwinMinVersionHook "13.0")
    freetype
    libiconv
  ]
  ++ optionals scriptingSupport ([ luajit ] ++ optional isLinux python3)
  ++ optional jackSupport libjack2
  ++ optional vlcSupport libvlc
  ++ optional webrtcSupport libdatachannel
  ++ optional alsaSupport alsa-lib
  ++ optional pulseaudioSupport libpulseaudio
  ++ optionals pipewireSupport [
    pipewire
    libdrm
  ]
  ++ optional ajaSupport libajantv2
  ++ optional browserSupport cef
  ++ optional withFdk fdk_aac;

  propagatedBuildInputs = [ simde ];

  postPatch = ''
    cp ${./CMakeUserPresets.json} ./CMakeUserPresets.json
  '';

  # clang and swiftc cache the SDK's modules (mac-avcapture's @import) in the
  # user's cache directory, which a sandbox withholds, and then under $HOME.
  preConfigure = lib.optionalString isDarwin ''
    export HOME=$(mktemp -d)
  '';

  cmakeFlags = [
    "--preset"
    "nixpkgs-${if isDarwin then "darwin" else "linux"}"
    (lib.cmakeFeature "OBS_VERSION_OVERRIDE" finalAttrs.version)
    # Module search paths are built from it relative to the executable
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    "-Wno-dev" # kill dev warnings that are useless for packaging
    (lib.cmakeBool "ENABLE_JACK" jackSupport)
    (lib.cmakeBool "ENABLE_VLC" vlcSupport)
    (lib.cmakeBool "ENABLE_QSV11" (isLinux && stdenv.hostPlatform.isx86_64))
    (lib.cmakeBool "ENABLE_LIBFDK" withFdk)
    (lib.cmakeBool "ENABLE_SCRIPTING" scriptingSupport)
    (lib.cmakeBool "ENABLE_ALSA" alsaSupport)
    (lib.cmakeBool "ENABLE_PULSEAUDIO" pulseaudioSupport)
    (lib.cmakeBool "ENABLE_PIPEWIRE" pipewireSupport)
    (lib.cmakeBool "ENABLE_AJA" ajaSupport)
    (lib.cmakeBool "ENABLE_BROWSER" browserSupport)
    (lib.cmakeBool "ENABLE_WEBRTC" webrtcSupport)
    (lib.cmakeBool "CMAKE_COMPILE_WARNING_AS_ERROR" false)
  ]
  ++ optionals isLinux [
    # ECM is a build-time tool, so strictDeps hides it from find_package
    (lib.cmakeFeature "ECM_DIR" "${kdePackages.extra-cmake-modules}/share/ECM/cmake")
  ]
  ++ optionals isDarwin [
    (lib.cmakeFeature "CMAKE_OSX_ARCHITECTURES" stdenv.hostPlatform.darwinArch)
    (lib.cmakeFeature "CMAKE_Swift_COMPILER" (lib.getExe' swift "swiftc"))
    # Not swift's clang, first in PATH, which fails on the SDK's modules.
    (lib.cmakeFeature "CMAKE_C_COMPILER" "${stdenv.cc}/bin/clang")
    (lib.cmakeFeature "CMAKE_CXX_COMPILER" "${stdenv.cc}/bin/clang++")
    (lib.cmakeFeature "CMAKE_OBJC_COMPILER" "${stdenv.cc}/bin/clang")
    (lib.cmakeFeature "CMAKE_OBJCXX_COMPILER" "${stdenv.cc}/bin/clang++")
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
    # For prebuilt plugins, which link Qt through the rpath.
    (lib.cmakeFeature "CMAKE_INSTALL_RPATH" "${qt6.qtbase}/lib;${qt6.qtsvg}/lib")
    (lib.cmakeFeature "SPARKLE_APPCAST_URL" "")
    (lib.cmakeFeature "SPARKLE_PUBLIC_KEY" "")
    (lib.cmakeBool "ENABLE_VIRTUALCAM" false)
    (lib.cmakeBool "ENABLE_SYPHON" false)
    (lib.cmakeBool "ENABLE_SCRIPTING_PYTHON" false)
  ]
  ++ lib.optional browserSupport (lib.cmakeFeature "CEF_ROOT_DIR" "${cef}");

  # What Xcode would embed in the bundle: OBS's frameworks, libraries and
  # plugins, Lua's module, CEF and its helpers, and Qt's plugins, where the
  # bundle's qt.conf has Qt look for them.
  postInstall = lib.optionalString isDarwin (
    ''
      contents=$out/Applications/OBS.app/Contents
      mkdir -p $out/Applications
      mv $out/OBS.app $out/Applications/
      mkdir -p $contents/Frameworks $contents/PlugIns

      cp -R libobs/libobs.framework frontend/api/obs-frontend-api.dylib \
        libobs-opengl/libobs-opengl.dylib libobs-metal/libobs-metal.dylib $contents/Frameworks/
      find . -path ./frontend/OBS.app -prune -o -name '*.plugin' -prune -exec cp -R {} $contents/PlugIns/ \;
      lndir -silent ${qt6.qtbase}/${qt6.qtbase.qtPluginPrefix} $contents/PlugIns
      lndir -silent ${qt6.qtsvg}/${qt6.qtbase.qtPluginPrefix} $contents/PlugIns
    ''
    + lib.optionalString scriptingSupport ''
      cp shared/obs-scripting/obs-scripting.dylib $contents/Frameworks/
      cp shared/obs-scripting/obslua/obslua.so $contents/PlugIns/
    ''
    + lib.optionalString browserSupport ''
      ln -s "${cef}/${cef.buildType}/Chromium Embedded Framework.framework" $contents/Frameworks/
      cp -R plugins/obs-browser/OBS\ Helper*.app $contents/Frameworks/
    ''
    + ''
      cp ../cmake/macos/resources/AppIcon.icns $contents/Resources/
      substitute ${./Info.plist} $contents/Info.plist --subst-var-by version ${finalAttrs.version}
      makeBinaryWrapper $contents/MacOS/OBS $out/bin/obs

      # libobs and obs-frontend-api to build plugins with, and libobs where the
      # cc-wrapper and CMake look for a dependency's frameworks
      cmake --install . --component Development --prefix $out
      mkdir $out/Library
      ln -s ../Frameworks $out/Library/Frameworks
    ''
  );

  # For plugins on darwin: OBS's plugin template without Xcode, and their
  # bundles in lib/obs-plugins.
  setupHook = if isDarwin then ./setup-hook.sh else null;

  dontWrapQtApps = isDarwin;
  dontWrapGApps = true;
  preFixup = lib.optionalString isLinux (
    ''
      qtWrapperArgs+=(''${gappsWrapperArgs[@]})
    ''
    # CEF's files are copied from cef-binary, which has already patched them:
    # take them out of fixup and link them back afterwards.
    + lib.optionalString browserSupport ''
      for file in ${cef}/${cef.buildType}/*; do
        rm -rf "$out/lib/obs-modules/core/''${file##*/}"
      done
    ''
  );

  # libobs opens its graphics module (libobs-opengl) from $out/lib. The
  # driver's libraries come first, from autoAddDriverRunpath.
  postFixup = lib.optionalString isLinux (
    ''
      find $out/lib -maxdepth 1 -name 'lib*.so*' -type f -print0 \
        | xargs -0 patchelf --add-rpath "$out/lib:${lib.makeLibraryPath runtimeLibraries}"
      find $out/lib/obs-modules/core -name '*.so' -type f -print0 \
        | xargs -0 patchelf --add-rpath "$out/lib:${lib.makeLibraryPath runtimeLibraries}"
    ''
    + lib.optionalString browserSupport ''
      ln -s ${cef}/${cef.buildType}/* $out/lib/obs-modules/core/
    ''
  );

  passthru = {
    inherit cef python3;
    updateScript = ./update.sh;

    # obs-studio-plugins, built against this OBS
    plugins = obs-studio-plugins.override (prev: {
      callPackage = path: args: prev.callPackage path ({ obs-studio = finalAttrs.finalPackage; } // args);
    });

    # OBS with plugins from its plugin set, as
    # obs-studio.withPlugins (plugins: [ plugins.wlrobs ])
    withPlugins =
      f:
      wrapOBS.override { obs-studio = finalAttrs.finalPackage; } {
        plugins = f finalAttrs.passthru.plugins;
      };

    tests = {
      nixos = nixosTests.obs-studio;
      # Every plugin for this platform
      wrapped = finalAttrs.finalPackage.withPlugins (
        plugins:
        lib.filter (
          plugin:
          lib.isDerivation plugin
          && lib.meta.availableOn stdenv.hostPlatform plugin
          # skips plugins with unfree dependencies, e.g. distroav
          && (builtins.tryEval plugin.outPath).success
        ) (lib.attrValues plugins)
      );
    };
  };

  meta = {
    description = "Free and open source software for video recording and live streaming";
    longDescription = ''
      OBS Studio is a rewrite of what was formerly known as Open Broadcaster
      Software, software for efficiently recording and streaming live video.
    '';
    homepage = "https://obsproject.com";
    changelog = "https://github.com/obsproject/obs-studio/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      jb55
      materus
      fpletz
      moeleak
      mistyttm
    ];
    teams = with lib.teams; [ obs ];
    license = with lib.licenses; [ gpl2Plus ] ++ optional withFdk fraunhofer-fdk;
    platforms = [
      "x86_64-linux"
      "i686-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "obs";
  };
})
