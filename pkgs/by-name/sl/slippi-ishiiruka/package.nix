{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,

  # nativeBuildInputs
  cmake,
  pkg-config,
  cargo,
  rustc,
  wrapGAppsHook3,

  # buildInputs
  alsa-lib,
  bluez,
  curl,
  ffmpeg,
  glib,
  gtk3,
  libao,
  libevdev,
  libGL,
  libpng,
  libpulseaudio,
  libusb1,
  libx11,
  libxext,
  libxi,
  libxrandr,
  libxxf86vm,
  lzo,
  miniupnpc,
  openal,
  portaudio,
  udev,
  vulkan-loader,
  zlib,

  testers,
  nix-update-script,
  xvfb-run,

  # Build the replay-playback flavour instead of the netplay one.
  playback ? false,
}:

let
  exeName = if playback then "slippi-ishiiruka-playback" else "slippi-ishiiruka";
in
stdenv.mkDerivation (finalAttrs: {
  pname = exeName;
  # Netplay and playback ship together from this tag; slippi-launcher serves both
  # to its stable channel. Keep in step with upstream: matchmaking refuses outdated clients.
  version = "3.7.0";

  src = fetchFromGitHub {
    owner = "project-slippi";
    repo = "Ishiiruka";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0KF+xdezp8NW71NKg39qiY+2zh3AC1770qTZZ9chNHM=";
    fetchSubmodules = true;
  };

  cargoRoot = "Externals/SlippiRustExtensions";
  cargoDeps = rustPlatform.fetchCargoVendor {
    # Shared by both flavours.
    pname = "slippi-ishiiruka";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/${finalAttrs.cargoRoot}";
    hash = "sha256-uhNOvB8CHgrJqxjkEr93U3Dbo/ShcQ6G8Ysb/jp6K+w=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    cargo
    rustc
    rustPlatform.cargoSetupHook
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    bluez
    curl
    ffmpeg
    gtk3
    libao
    libevdev
    libGL
    libpng
    libpulseaudio
    libusb1
    libx11
    libxext
    libxi
    libxrandr
    libxxf86vm
    lzo
    miniupnpc
    openal
    portaudio
    udev
    vulkan-loader
    zlib
  ];

  postPatch = ''
    # CMake 4 no longer allows mixing plain and keyword target_link_libraries on a target.
    substituteInPlace Source/Core/DolphinWX/CMakeLists.txt \
      --replace-fail '"''${DOLPHIN_EXE}" PUBLIC slippi_rust_extensions' '"''${DOLPHIN_EXE}" slippi_rust_extensions'
    substituteInPlace Source/Core/VideoCommon/CMakeLists.txt \
      --replace-fail 'videocommon PRIVATE' 'videocommon'
    substituteInPlace Source/Core/VideoBackends/Vulkan/CMakeLists.txt \
      --replace-fail 'videovulkan PRIVATE' 'videovulkan'
  '';

  cmakeFlags = [
    (lib.cmakeBool "IS_PLAYBACK" playback)
    # Upstream links its bundled wxWidgets 3.1 statically; do the same.
    (lib.cmakeBool "CMAKE_DISABLE_FIND_PACKAGE_wxWidgets" true)
    # Keep Sys apart from dolphin-emu's share/dolphin-emu, and from the other flavour.
    (lib.cmakeFeature "datadir" "${placeholder "out"}/share/${exeName}")
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
    # Old sources lean on <cstdint> arriving transitively, which newer GCCs no longer do.
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-include cstdint")
    # The bundled FindGTK3 doesn't look in glib's split-out config header dir.
    (lib.cmakeFeature "GTK3_GLIBCONFIG_INCLUDE_DIR" "${lib.getLib glib}/lib/glib-2.0/include")
  ];

  postInstall = ''
    # Built by corrosion but not installed by upstream's CMake.
    install -Dm755 Source/Core/DolphinWX/libslippi_rust_extensions.so -t $out/lib
    # Static libs and CMake config from the bundled cubeb and open-vcdiff.
    rm -r $out/lib/cmake $out/lib/*.a

    # Rename everything that would collide with dolphin-emu.
    mv $out/bin/dolphin-emu $out/bin/${exeName}

    # The launcher starts these itself; no desktop entry, as upstream's AppImages.
    rm -r $out/share/applications
    for f in $out/share/icons/hicolor/*/apps/dolphin-emu.* $out/share/man/man6/dolphin-emu*.6; do
      name=$(basename "$f")
      mv "$f" "$(dirname "$f")/${exeName}''${name#dolphin-emu}"
    done
  ''
  + lib.optionalString playback ''
    # As upstream's build-linux.sh: playback replaces the netplay gecko codes.
    rm -r $out/share/${exeName}/sys/GameSettings
    cp -r $src/Data/PlaybackGeckoCodes $out/share/${exeName}/sys/GameSettings
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ vulkan-loader ]})
  '';

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      # Prints the version, then exits non-zero.
      command = "${lib.getExe xvfb-run} ${exeName} --version || true";
    };
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://slippi.gg";
    changelog = "https://github.com/project-slippi/Ishiiruka/releases/tag/v${finalAttrs.version}";
    description =
      "Ishiiruka-based Slippi Dolphin for Super Smash Bros. Melee"
      + (if playback then ", replay playback build" else ", netplay build");
    longDescription = ''
      The Dolphin builds slippi-launcher uses by default: one for Slippi Online
      netplay, and a separate one for watching replays.
    '';
    license = lib.licenses.gpl2Plus;
    mainProgram = exeName;
    # Upstream's macOS build forces x86_64, which nixpkgs no longer targets, and its
    # aarch64 build references a TextureDecoder_Generic.cpp that isn't in the tree.
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ mistyttm ];
    teams = with lib.teams; [ gaming ];
  };
})
