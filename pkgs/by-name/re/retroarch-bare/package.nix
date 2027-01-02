{
  lib,
  stdenv,
  # deps
  alsa-lib,
  dbus,
  fetchFromGitHub,
  ffmpeg_7,
  freetype,
  gamemode,
  libdrm,
  libGL,
  libpulseaudio,
  libv4l,
  libx11,
  libxdmcp,
  libxext,
  libxkbcommon,
  libxxf86vm,
  makeBinaryWrapper,
  mbedtls,
  moltenvk,
  libgbm,
  nixosTests,
  nvidia_cg_toolkit,
  pipewire,
  pkg-config,
  python3,
  qt6,
  SDL2,
  udev,
  unstableGitUpdater,
  vulkan-loader,
  wayland,
  wayland-scanner,
  wrapGAppsHook3,
  # wrapper deps
  libretro,
  libretro-core-info,
  libretro-database,
  retroarch-assets,
  retroarch-bare,
  retroarch-joypad-autoconfig,
  symlinkJoin,
  writeText,
  # params
  enableNvidiaCgToolkit ? false,
  withGamemode ? stdenv.hostPlatform.isLinux,
  withVulkan ? stdenv.hostPlatform.isLinux,
  withWayland ? stdenv.hostPlatform.isLinux,
}:

let
  runtimeLibs =
    lib.optional withVulkan vulkan-loader ++ lib.optional withGamemode (lib.getLib gamemode);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "retroarch-bare";
  version = "1.22.2-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "RetroArch";
    hash = "sha256-z3TQMLK0q+SAMMSV5nrFlf1yv8INOoq6+LINoksNpwk=";
    rev = "a72a6593f26797a26a8e8c157d4a72d845364719";
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Prebuilt, installPhase adds the one from nixpkgs instead
    rm -r pkg/apple/Frameworks/MoltenVK.xcframework

    # Upstream's app defaults to Vulkan too, but only when Metal is enabled
    substituteInPlace configuration.c \
      --replace-fail '#if defined(HAVE_METAL)' '#if defined(HAVE_METAL) || defined(HAVE_VULKAN)'

    substituteInPlace pkg/apple/OSX/Info_Metal.plist \
      --replace-fail '<key>CFBundleIdentifier</key>' \
        '<key>CFBundleIconFile</key><string>retroarch</string><key>CFBundleIdentifier</key>'
  '';

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    qt6.wrapQtAppsHook
    wrapGAppsHook3
  ]
  ++ lib.optional withWayland wayland
  ++ lib.optional (runtimeLibs != [ ] || stdenv.hostPlatform.isDarwin) makeBinaryWrapper;

  buildInputs = [
    ffmpeg_7
    freetype
    mbedtls
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    libGL
    python3
    qt6.qtbase
    SDL2
  ]
  ++ lib.optional enableNvidiaCgToolkit nvidia_cg_toolkit
  ++ lib.optional withVulkan vulkan-loader
  ++ lib.optionals withWayland [
    wayland
    wayland-scanner
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    libx11
    libxdmcp
    libxext
    libxxf86vm
    libdrm
    libpulseaudio
    libv4l
    libxkbcommon
    libgbm
    pipewire
    udev
  ];

  enableParallelBuilding = true;

  configureFlags = [
    "--disable-update_cores"
    "--enable-mbedtls"
    "--disable-update_assets"
    "--disable-update_core_info"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--enable-dbus"
    "--enable-egl"
    "--enable-kms"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Needs the Metal compiler of Xcode
    "--disable-metal"
    "--disable-qt"
    "--disable-sdl"
    "--disable-sdl2"
  ];

  # The linker already signs the binary, sigtool can't sign bundles
  makeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "MACOS_LEGACY=1"
    "MINVERFLAGS=-mmacosx-version-min=${stdenv.hostPlatform.darwinMinVersion}"
  ];

  buildFlags = lib.optionals stdenv.hostPlatform.isDarwin [ "bundle" ];

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r RetroArch.app $out/Applications
    install -Dm644 media/retroarch.icns -t $out/Applications/RetroArch.app/Contents/Resources
    # Some cores load it by name too, from the rpath of RetroArch
    mkdir $out/Applications/RetroArch.app/Contents/Frameworks
    ln -s ${lib.getLib moltenvk}/lib/libMoltenVK.dylib \
      $out/Applications/RetroArch.app/Contents/Frameworks/MoltenVK
    makeWrapper $out/Applications/RetroArch.app/Contents/MacOS/RetroArch $out/bin/retroarch

    runHook postInstall
  '';

  postInstall =
    lib.optionalString (runtimeLibs != [ ]) ''
      wrapProgram $out/bin/retroarch \
        --prefix LD_LIBRARY_PATH ':' ${lib.makeLibraryPath runtimeLibs}
    ''
    + lib.optionalString enableNvidiaCgToolkit ''
      wrapProgram $out/bin/retroarch-cg2glsl \
        --prefix PATH ':' ${lib.makeBinPath [ nvidia_cg_toolkit ]}
    ''
    + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
      mkdir -p $out/share/icons/hicolor/scalable
      mv $out/share/{pixmaps,icons/hicolor/scalable/apps}
    '';

  preFixup = lib.optionalString (!enableNvidiaCgToolkit && !stdenv.hostPlatform.isDarwin) ''
    rm $out/bin/retroarch-cg2glsl
    rm $out/share/man/man6/retroarch-cg2glsl.6*
  '';

  passthru = {
    tests = {
      inherit (nixosTests) retroarch;
      wrapper = nixosTests.retroarch-wrapper;
    };
    updateScript = unstableGitUpdater {
      # The last release is too many commits ago for a shallow clone
      shallowClone = false;
      tagPrefix = "v";
    };
    wrapper =
      {
        cores ? [ ],
        settings ? { },
      }:
      import ./wrapper.nix {
        inherit
          lib
          libretro
          makeBinaryWrapper
          retroarch-bare
          stdenv
          symlinkJoin
          writeText
          cores
          ;
        settings = {
          assets_directory = "${retroarch-assets}/share/retroarch/assets";
          content_database_path = "${libretro-database}/share/libretro/database/rdb";
          joypad_autoconfig_dir = "${retroarch-joypad-autoconfig}/share/libretro/autoconfig";
          libretro_info_path = "${libretro-core-info}/share/retroarch/cores";
        }
        // settings;
      };
  };

  meta = {
    homepage = "https://libretro.com";
    description = "Multi-platform emulator frontend for libretro cores";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    changelog = "https://github.com/libretro/RetroArch/blob/${finalAttrs.src.rev}/CHANGES.md";
    maintainers = with lib.maintainers; [
      kolbycrouch
    ];
    teams = [ lib.teams.libretro ];
    mainProgram = "retroarch";
  };
})
