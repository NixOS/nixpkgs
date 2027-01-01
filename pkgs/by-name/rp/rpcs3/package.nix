{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
  darwinMinVersionHook,
  makeWrapper,
  moltenvk,
  pkg-config,
  git,
  qt6Packages,
  openal,
  glew,
  vulkan-headers,
  vulkan-loader,
  libpng,
  libsm,
  ffmpeg,
  libevdev,
  libusb1,
  zlib,
  curl,
  python3,
  pugixml,
  protobuf_33,
  llvm,
  cubeb,
  opencv,
  enableDiscordRpc ? false,
  faudioSupport ? true,
  faudio,
  sdl3,
  waylandSupport ? stdenv.hostPlatform.isLinux,
  wayland,
  wrapGAppsHook3,
  miniupnpc,
  rtmidi,
  glslang,
  zstd,
  hidapi,
  vulkan-memory-allocator,
}:

let
  inherit (qt6Packages)
    qtbase
    qtmultimedia
    wrapQtAppsHook
    qtwayland
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rpcs3";
  version = "0.0.44-unstable-2026-12-17";

  src = fetchFromGitHub {
    owner = "RPCS3";
    repo = "rpcs3";
    rev = "253dc1f6cf3abf9269ea14320e115e5a4e3a852f";
    postCheckout = ''
      cd $out/3rdparty
      git submodule update --init \
        fusion/fusion asmjit/asmjit yaml-cpp/yaml-cpp SoundTouch/soundtouch stblib/stb \
        feralinteractive/feralinteractive wolfssl/wolfssl
    '';
    hash = "sha256-JfeWwUCAOy7bwca3BWiI4b2W4+/CHPO0lmWHwlro8VI=";
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      "--use-github-releases"
    ];
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Use our hidapi
    substituteInPlace 3rdparty/hidapi/CMakeLists.txt \
      --replace-fail "hidapi-hidraw" "hidapi"
    substituteInPlace rpcs3/Input/hid_instance.cpp \
      --replace-fail '"3rdparty/hidapi/hidapi/mac/hidapi_darwin.h"' "<hidapi_darwin.h>"

    # Disable the updater like on Linux, it replaces the app. Only the updater
    # needs 7zip
    substituteInPlace 3rdparty/7zip/CMakeLists.txt \
      --replace-fail "WIN32 OR APPLE" "WIN32"
    substituteInPlace rpcs3/rpcs3qt/update_manager.cpp \
      --replace-fail "defined(_WIN32) || defined(__APPLE__)" "defined(_WIN32)" \
      --replace-fail "#ifdef __linux__" "#ifndef _WIN32" \
      --replace-fail $'#elif defined(__APPLE__)\n\t// Execute' $'#elif 0\n\t// Execute'
  '';

  preConfigure = ''
    cat > ./rpcs3/git-version.h <<EOF
    #define RPCS3_GIT_VERSION "nixpkgs-${lib.sources.shortRev finalAttrs.src.rev}"
    #define RPCS3_GIT_FULL_BRANCH "RPCS3/rpcs3/master"
    #define RPCS3_GIT_BRANCH "HEAD"
    #define RPCS3_GIT_VERSION_NO_UPDATE 1
    EOF
  '';

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" false)
    (lib.cmakeBool "USE_SYSTEM_ZLIB" true)
    (lib.cmakeBool "USE_SYSTEM_LIBUSB" true)
    (lib.cmakeBool "USE_SYSTEM_LIBPNG" true)
    (lib.cmakeBool "USE_SYSTEM_FFMPEG" true)
    (lib.cmakeBool "USE_SYSTEM_CURL" true)
    (lib.cmakeBool "USE_SYSTEM_FAUDIO" true)
    (lib.cmakeBool "USE_SYSTEM_OPENAL" true)
    (lib.cmakeBool "USE_SYSTEM_PUGIXML" true)
    (lib.cmakeBool "USE_SYSTEM_PROTOBUF" true)
    (lib.cmakeBool "USE_SYSTEM_SDL" true)
    (lib.cmakeBool "USE_SYSTEM_OPENCV" true)
    (lib.cmakeBool "USE_SYSTEM_CUBEB" true)
    (lib.cmakeBool "USE_SYSTEM_MINIUPNPC" true)
    (lib.cmakeBool "USE_SYSTEM_RTMIDI" true)
    (lib.cmakeBool "USE_SYSTEM_GLSLANG" true)
    (lib.cmakeBool "USE_SYSTEM_ZSTD" true)
    (lib.cmakeBool "USE_SYSTEM_HIDAPI" true)
    (lib.cmakeBool "USE_SYSTEM_VULKAN_MEMORY_ALLOCATOR" true)
    (lib.cmakeBool "USE_SDL" true)
    (lib.cmakeBool "WITH_LLVM" true)
    (lib.cmakeBool "BUILD_LLVM" false)
    (lib.cmakeBool "USE_NATIVE_INSTRUCTIONS" false)
    (lib.cmakeBool "USE_DISCORD_RPC" enableDiscordRpc)
    (lib.cmakeBool "USE_FAUDIO" faudioSupport)
    (lib.cmakeBool "BUNDLE_UDEV_RULES" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeBool "USE_LTO" false)
    (lib.cmakeBool "USE_SYSTEM_MVK" true)
    # Use our OpenAL instead of Apple's framework
    (lib.cmakeFeature "OPENAL_INCLUDE_DIR" "${openal}/include/AL")
    (lib.cmakeFeature "OPENAL_LIBRARY" "${openal}/lib/libopenal.dylib")
    # macdeployqt would copy Qt into the bundle
    (lib.cmakeFeature "MACDEPLOYQT_EXECUTABLE" "true")
  ];

  # Crashes with the firmware installed, PPUAnalyser.cpp makes a std::span
  # that ends before its start
  hardeningDisable = [ "libcxxhardeningfast" ];

  dontWrapGApps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    git
    wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    makeWrapper
  ];

  buildInputs = [
    qtbase
    qtmultimedia
    openal
    vulkan-headers
    vulkan-loader
    libpng
    ffmpeg
    zlib
    libusb1
    curl
    python3
    pugixml
    sdl3
    protobuf_33
    # Same version as Mesa's, mixing two versions crashes
    llvm
    opencv.cxxdev
    cubeb
    miniupnpc
    rtmidi
    glslang
    zstd
    hidapi
    vulkan-memory-allocator
  ]
  ++ lib.optional faudioSupport faudio
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glew
    libevdev
    libsm
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # os_sync_wait_on_address
    (darwinMinVersionHook "14.4")
    moltenvk
  ]
  ++ lib.optionals waylandSupport [
    wayland
    qtwayland
  ];

  doInstallCheck = true;

  # upstream's CMake only installs on Linux
  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r bin/rpcs3.app $out/Applications/RPCS3.app
    makeWrapper $out/Applications/RPCS3.app/Contents/MacOS/rpcs3 $out/bin/rpcs3
  '';

  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  meta = {
    description = "PS3 emulator/debugger";
    homepage = "https://rpcs3.net/";
    maintainers = with lib.maintainers; [
      iedame
      ilian
    ];
    license = [
      lib.licenses.gpl2Only
      # Vendors wolfSSL, which changed its licence from
      # `GPL-2.0-or-later` to `GPL-3.0-or-later`, which is incompatible
      # with RPCS3’s `GPL-2.0-only`. They have a “GPLv2 exception list”
      # (<https://github.com/wolfSSL/wolfssl/blob/v5.9.1-stable/LICENSING>),
      # but this is dubious; either the exception likely negates the
      # licence change by letting you take wolfSSL out of a
      # `GPL-2.0-only` combination and redistribute it under those
      # terms, negating the licence change entirely, or else it doesn’t
      # allow distribution of the combination under the `GPL-2.0-only`
      # at all and therefore would still constitute a licence
      # violation to redistribute.
      #
      # We use `lib.licenses.unfree` to represent this awkward
      # situation and keep Hydra from building the package.
      lib.licenses.gpl3Plus
      lib.licenses.unfree
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "rpcs3";
  };
})
