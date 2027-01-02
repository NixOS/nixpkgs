{
  lib,
  rustPackages_1_100,
  fetchFromGitHub,
  aws-lc,
  cmake,
  copyDesktopItems,
  dbus,
  fontconfig,
  freetype,
  gtk3,
  libayatana-appindicator,
  libx11,
  libxcb,
  libxext,
  libxkbcommon,
  makeDesktopItem,
  openssl,
  pkg-config,
  udev,
  vulkan-loader,
  wayland,
  wrapGAppsHook3,
  xdg-utils,
}:

# GPUI uses std::mem::DropGuard, stabilized in Rust 1.100.
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nyaterm";
  version = "2.1.5";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nyakang";
    repo = "nyaterm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uHxK23KrYYWs6CgdkSxdIIYJlngU1uFIT3zycN3I93g=";
  };

  cargoHash = "sha256-4mnaaYQ3EfPxg4tGE7IoJuaH9hpK6YiMUSUoP518a7w=";

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    pkg-config
    wrapGAppsHook3
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    aws-lc
    dbus
    fontconfig
    freetype
    gtk3
    libayatana-appindicator
    libx11
    libxcb
    libxext
    libxkbcommon
    openssl
    udev
    wayland
  ];

  # Updates are managed by Nix.
  env.NYATERM_PACKAGE_MANAGER = "nix";

  desktopItems = [
    (makeDesktopItem {
      name = "nyaterm";
      desktopName = "NyaTerm";
      comment = finalAttrs.meta.description;
      exec = "nyaterm %U";
      icon = "nyaterm";
      categories = [
        "System"
        "TerminalEmulator"
      ];
      mimeTypes = [
        "x-scheme-handler/nyaterm"
        "x-scheme-handler/ssh"
        "x-scheme-handler/telnet"
      ];
      startupWMClass = "nyaterm";
    })
  ];

  postInstall = ''
    for size in 32 64 128 256 512; do
      dimensions="$size"x"$size"
      install -Dm644 "crates/nyaterm-app/resources/icons/$dimensions.png" \
        "$out/share/icons/hicolor/$dimensions/apps/nyaterm.png"
    done
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libayatana-appindicator
          libxkbcommon
          vulkan-loader
          wayland
        ]
      }"
    )
  '';

  # Some workspace tests need a graphical session or network services.
  doCheck = false;

  meta = {
    description = "GPU-accelerated SSH client and terminal workspace";
    homepage = "https://nyaterm.app";
    changelog = "https://github.com/nyakang/nyaterm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.maxim-palshin ];
    mainProgram = "nyaterm";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
