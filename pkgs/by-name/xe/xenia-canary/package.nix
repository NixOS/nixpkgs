{
  lib,
  python3,
  gtk3,
  lz4,
  sdl3,
  pkg-config,
  vulkan-loader,
  ninja,
  cmake,
  libuuid,
  alsa-lib,
  wrapGAppsHook3,
  makeDesktopItem,
  copyDesktopItems,
  glslang,
  spirv-tools,
  symlinkJoin,
  llvmPackages_20,
  autoPatchelfHook,
  unstableGitUpdater,
  fetchFromGitHub,
}:

let
  vulkan-sdk = symlinkJoin {
    name = "vulkan-sdk";
    paths = [
      glslang
      spirv-tools
    ];
  };
in
llvmPackages_20.stdenv.mkDerivation {
  pname = "xenia-canary";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
  version = "0-unstable-2026-12-06";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-06";
=======
  version = "0-unstable-2026-11-30";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xenia-canary";
    repo = "xenia-canary";
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "8db8b2e5ff2064f48bb7079bd9904ff8bc98cfb7";
    hash = "sha256-AXKmKpf+0VstVpIMRMEYGKMqJ4aB7Qs+wxq1ToZjZEc=";
=======
<<<<<<< HEAD
    rev = "8db8b2e5ff2064f48bb7079bd9904ff8bc98cfb7";
    hash = "sha256-AXKmKpf+0VstVpIMRMEYGKMqJ4aB7Qs+wxq1ToZjZEc=";
=======
    rev = "47c5fe5dc793e91ad6dc0f319a50705bae994b6b";
    hash = "sha256-fEp1ukJljVQwpzUcsr/soZfFgW4ANbCOeaXfoe4hpIs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "47c5fe5dc793e91ad6dc0f319a50705bae994b6b";
    hash = "sha256-fEp1ukJljVQwpzUcsr/soZfFgW4ANbCOeaXfoe4hpIs=";
=======
    rev = "8db8b2e5ff2064f48bb7079bd9904ff8bc98cfb7";
    hash = "sha256-AXKmKpf+0VstVpIMRMEYGKMqJ4aB7Qs+wxq1ToZjZEc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dontConfigure = true;

  nativeBuildInputs = [
    python3
    pkg-config
    ninja
    cmake
    wrapGAppsHook3
    copyDesktopItems
    glslang
    spirv-tools
    llvmPackages_20.lld
    autoPatchelfHook
    alsa-lib
    libuuid
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    "-Wno-error=unused-result"
  ];

  buildInputs = [
    gtk3
    lz4
    sdl3
  ];

  buildPhase = ''
    runHook preBuild
    export VULKAN_SDK="${vulkan-sdk}"
    python3 xenia-build.py setup
    python3 xenia-build.py build --config=release
    runHook postBuild
  '';

  runtimeDependencies = [
    vulkan-loader
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "xenia_canary";
      desktopName = "Xenia Canary";
      genericName = "Xbox 360 Emulator";
      exec = "xenia_canary";
      comment = "Xbox 360 Emulator Research Project";
      icon = "xenia-canary";
      startupWMClass = "Xenia_canary";
      categories = [
        "Game"
        "Emulator"
      ];
      keywords = [ "xbox" ];
    })
  ];

  installPhase = ''
    runHook preInstall
    find ./build/bin -mindepth 3 -maxdepth 3 -type f -executable -exec install -Dm755 {} -t $out/bin \;
    for width in 16 32 48 64 128 256; do
      install -Dm644 assets/icon/$width.png $out/share/icons/hicolor/''${width}x''${width}/apps/xenia-canary.png
    done
    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Xbox 360 Emulator Research Project";
    homepage = "https://github.com/xenia-canary/xenia-canary";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      iedame
      tuxy
    ];
    mainProgram = "xenia_canary";
    platforms = [ "x86_64-linux" ];
  };
}
