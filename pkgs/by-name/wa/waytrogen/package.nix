{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  wrapGAppsHook4,
  nix-update-script,
  stdenv,
  meson,
  ninja,
  cargo,
  rustc,
  sqlite,
  openssl,
  desktop-file-utils,
  bash,
  dbus,
  gtk4,
  ffmpeg,
  libx11,
  libxcursor,
  libxrandr,
  libxi,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  xdg-utils,
  xdg-desktop-portal,
  libGL,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "waytrogen";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "nikolaizombie1";
    repo = "waytrogen";
    tag = finalAttrs.version;
    hash = "sha256-3whabM2leDPZS276FRCC5q6XSKWCIisQ0HLM8l8T5WE=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-5XgajiMJpiy7OzsrrsKwxC4dstvSj5JDU3Iw0zOnfMM=";
  };
  postPatch = ''
    substituteInPlace src/meson.build \
    --replace-fail "'target' / 'completions'" "'target' / 'release' / 'completions'"
  '';

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
    meson
    ninja
    rustPlatform.cargoSetupHook
    cargo
    rustc
    desktop-file-utils
    bash
    dbus
    sqlite
    gtk4
    dbus
    xdg-utils
    xdg-desktop-portal
  ];

  buildInputs = [
    sqlite
    openssl
    gtk4
    ffmpeg
    libx11
    libxcursor
    libxrandr
    libxi
    libxcb
    libxkbcommon
    vulkan-loader
    wayland
    dbus
    xdg-utils
    xdg-desktop-portal
  ];

  env = {
    OPENSSL_NO_VENDOR = 1;
  };

  passthru = {
    updateScript = nix-update-script { };
    tests = { };
  };

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          vulkan-loader
          libGL
          dbus
        ]
      }
    )
  '';

  meta = {
    description = "Lightning fast wallpaper setter for Wayland";
    longDescription = ''
      A GUI wallpaper setter for Wayland that is a spiritual successor
      for the minimalistic wallpaper changer for X11 nitrogen. Written purely
      in the Rust 🦀 programming language. Supports hyprpaper, swaybg, mpvpaper, swww  and gSlapper wallpaper changers.
    '';
    homepage = "https://github.com/nikolaizombie1/waytrogen";
    changelog = "https://github.com/nikolaizombie1/waytrogen/releases/tag/${finalAttrs.version}";
    license = lib.licenses.unlicense;
    maintainers = with lib.maintainers; [
      genga898
      nikolaizombie1
    ];
    mainProgram = "waytrogen";
    platforms = lib.platforms.linux;
    badPlatforms = lib.platforms.darwin;
  };
})
