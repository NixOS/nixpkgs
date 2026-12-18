{
  config,
  uthash,
  lib,
  stdenv,
  runCommand,
  ninja,
  nv-codec-headers-12,
  fetchFromGitHub,
  fetchurl,
  addDriverRunpath,
  autoAddDriverRunpath,
  cudaSupport ? config.cudaSupport,
  cmake,
  fdk_aac,
  ffmpeg,
  jansson,
  libjack2,
  libxkbcommon,
  libpthread-stubs,
  libxdmcp,
  qt6,
  speex,
  libv4l,
  x264,
  curl,
  wayland,
  libx11,
  pkg-config,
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
  browserSupport ? true,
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
  decklinkSupport ? false,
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
in
stdenv.mkDerivation (finalAttrs: {
  pname = "obs-studio";
  version = "33.0.3";

  src = fetchFromGitHub {
    owner = "obsproject";
    repo = "obs-studio";
    tag = finalAttrs.version;
    hash = "sha256-171bpL3Mn/3RFqu1ATE+3u8xoVHqhCPQYM9HdqWv5OY=";
    fetchSubmodules = true;
  };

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
    addDriverRunpath
    wrapGAppsHook3
    kdePackages.extra-cmake-modules
  ]
  ++ optionals isDarwin [
    swift
    lndir
    makeBinaryWrapper
    darwin.autoSignDarwinBinariesHook
  ]
  ++ optional scriptingSupport swig
  ++ optional cudaSupport autoAddDriverRunpath;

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
    libdatachannel
    qrcodegencpp
    uthash
  ]
  ++ optionals isLinux [
    libjack2
    libv4l
    libxkbcommon
    libpthread-stubs
    libxdmcp
    wayland
    libvlc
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
    rnnoise
    freetype
    libiconv
  ]
  ++ optionals scriptingSupport ([ luajit ] ++ optional isLinux python3)
  ++ optional alsaSupport alsa-lib
  ++ optional pulseaudioSupport libpulseaudio
  ++ optionals pipewireSupport [
    pipewire
    libdrm
  ]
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
    (lib.cmakeBool "ENABLE_JACK" isLinux)
    (lib.cmakeBool "ENABLE_WEBRTC" true)
    (lib.cmakeBool "ENABLE_QSV11" (isLinux && stdenv.hostPlatform.isx86_64))
    (lib.cmakeBool "ENABLE_LIBFDK" withFdk)
    (lib.cmakeBool "ENABLE_SCRIPTING" scriptingSupport)
    (lib.cmakeBool "ENABLE_ALSA" alsaSupport)
    (lib.cmakeBool "ENABLE_PULSEAUDIO" pulseaudioSupport)
    (lib.cmakeBool "ENABLE_PIPEWIRE" pipewireSupport)
    (lib.cmakeBool "ENABLE_AJA" false) # TODO: fix linking against libajantv2
    (lib.cmakeBool "ENABLE_BROWSER" browserSupport)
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
    (lib.cmakeBool "CMAKE_COMPILE_WARNING_AS_ERROR" false)
    # For prebuilt plugins, which link Qt through the rpath.
    (lib.cmakeFeature "CMAKE_INSTALL_RPATH" "${qt6.qtbase}/lib;${qt6.qtsvg}/lib")
    (lib.cmakeFeature "SPARKLE_APPCAST_URL" "")
    (lib.cmakeFeature "SPARKLE_PUBLIC_KEY" "")
    (lib.cmakeBool "ENABLE_VIRTUALCAM" false)
    (lib.cmakeBool "ENABLE_SYPHON" false)
    (lib.cmakeBool "ENABLE_VLC" false)
    (lib.cmakeBool "ENABLE_SCRIPTING_PYTHON" false)
  ]
  ++ lib.optional browserSupport (lib.cmakeFeature "CEF_ROOT_DIR" "${cef}");

  env.NIX_CFLAGS_COMPILE = toString (
    [
      "-Wno-error=deprecated-declarations"
      "-Wno-error=sign-compare" # https://github.com/obsproject/obs-studio/issues/10200
    ]
    ++ optional isLinux "-Wno-error=stringop-overflow="
  );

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
    let
      wrapperLibraries = [
        libx11
        libvlc
        libGL
      ]
      ++ optionals decklinkSupport [ blackmagic-desktop-video ];
    in
    ''
      qtWrapperArgs+=(
        --prefix LD_LIBRARY_PATH : "$out/lib:${lib.makeLibraryPath wrapperLibraries}"
        ''${gappsWrapperArgs[@]}
      )
    ''
    + lib.optionalString browserSupport ''
      # Remove cef components before patchelf, otherwise it will fail
      rm $out/lib/obs-modules/core/libcef.so
      rm $out/lib/obs-modules/core/libEGL.so
      rm $out/lib/obs-modules/core/libGLESv2.so
      rm $out/lib/obs-modules/core/libvk_swiftshader.so
      rm $out/lib/obs-modules/core/libvulkan.so.1
      rm $out/lib/obs-modules/core/chrome-sandbox
    ''
  );

  postFixup = lib.optionalString isLinux (
    lib.concatStrings [
      ''
        addDriverRunpath $out/lib/lib*.so
        addDriverRunpath $out/lib/obs-modules/core/*.so
      ''

      (lib.optionalString browserSupport ''
        # Link cef components again after patchelfing other libs
        ln -sf ${cef}/${cef.buildType}/* $out/lib/obs-modules/core/
      '')
    ]
  );

  passthru = {
    inherit cef;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Free and open source software for video recording and live streaming";
    longDescription = ''
      This project is a rewrite of what was formerly known as "Open Broadcaster
      Software", software originally designed for recording and streaming live
      video content, efficiently
    '';
    homepage = "https://obsproject.com";
    changelog = "https://github.com/obsproject/obs-studio/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      jb55
      materus
      fpletz
      moeleak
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
