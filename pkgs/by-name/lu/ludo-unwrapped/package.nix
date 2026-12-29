{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxxf86vm,
  nix-update-script,
  openal,
  pkg-config,
  wayland,
}:

buildGoModule (finalAttrs: {
  pname = "ludo-unwrapped";
  version = "0.22.5";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "ludo";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-S2hyPhnQrIMOl75QcIhg4QPqbQ/F2TPzLNd9yfRiirU=";
  };

  patches = [
    # Let the wrapper set the cores, assets and database directories, and keep
    # store paths out of the user's settings.
    ./configurable-directories.patch
  ];

  # The vendor directory lacks C headers of the bundled GLFW
  proxyVendor = true;
  vendorHash = "sha256-wwocDOxlBFB+X55KQwPheGBzv5FXzRBVibXYbpD4nJE=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcursor
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxxf86vm
    openal
    wayland
  ];

  ldflags = [ "-s" ];

  checkFlags = [
    # Load a prebuilt core (x86_64 only on Linux), and one needs a display
    "-skip=^Test_coreLoad(Game)?$"
  ];

  postInstall = ''
    mkdir -p $out/share/ludo
    cp -r assets database $out/share/ludo
    install -Dm644 pkg/ludo.desktop -t $out/share/applications
    install -Dm644 assets/icon.svg $out/share/icons/hicolor/scalable/apps/ludo.svg
  '';

  passthru.updateScript = nix-update-script {
    # Skip test releases such as v0.22.5-pacing-test
    extraArgs = [ "--version-regex=^v([0-9.]+)$" ];
  };

  meta = {
    description = "Minimalist frontend for libretro emulator cores";
    homepage = "https://ludo.libretro.com";
    changelog = "https://github.com/libretro/ludo/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    teams = [ lib.teams.libretro ];
    mainProgram = "ludo";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
