{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  wayland-scanner,
  wrapGAppsHook4,
  wayland,
  wayland-protocols,
  libxkbcommon,
  libdrm,
  mesa,
  libglvnd,
  udev,
  libinput,
  seatd,
  glib,
  pipewire,
  vulkan-loader,
  vulkan-headers,
  libgbm,
  pam,
  xwayland,
  chromium,
  gtk4,
  webkitgtk_6_0,
  shared-mime-info,
  gsettings-desktop-schemas,
  servo,
  nix-update-script,
  shellBackend ? "chromium",
  chromiumBin ? null,
}:

assert lib.assertOneOf "shellBackend" shellBackend [
  "chromium"
  "webkitgtk"
  "servoshell"
];

let
  shellCrate =
    {
      chromium = "viewport-shell-chromium";
      webkitgtk = "viewport-shell-gtk";
      servoshell = "viewport-shell-servoshell";
    }
    .${shellBackend};

  dlopenLibraries = [
    vulkan-loader
    libgbm
    libglvnd
    libxkbcommon
    wayland
    seatd
    libinput
    udev
    pam
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "viewport";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "codebam";
    repo = "viewport";
    tag = "v${finalAttrs.version}";
    hash = "sha256-21YJHeVqLkC2RGjQK86vq3nsOz2AglisiR2xaQlFJHI=";
  };

  cargoHash = "sha256-Frf4SS7qcQsOznSdQQWRlD2P1x7o+fz4DUtZDPtcZUA=";

  __structuredAttrs = true;
  strictDeps = true;

  cargoBuildFlags = [
    "--package=viewport"
    "--package=${shellCrate}"
  ];

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    makeWrapper
    wayland-scanner
  ]
  ++ lib.optionals (shellBackend == "webkitgtk") [
    wrapGAppsHook4
  ];

  buildInputs = [
    wayland
    wayland-protocols
    libxkbcommon
    libdrm
    mesa
    libglvnd
    udev
    libinput
    seatd
    glib
    pipewire
    vulkan-loader
    vulkan-headers
    libgbm
    pam
  ]
  ++ lib.optionals (shellBackend == "webkitgtk") [
    gtk4
    webkitgtk_6_0
    shared-mime-info
    gsettings-desktop-schemas
  ];

  # Only viewport-shell-gtk needs GTK/WebKit environment wrapping; wrap it
  # explicitly in postFixup so viewport itself is not double-wrapped.
  dontWrapGApps = true;

  postInstall = ''
    install -dm0755 $out/share/viewport
    cp -r data/shell $out/share/viewport/shell
    install -Dm0644 data/fallback.html $out/share/viewport/fallback.html
    install -Dm0644 data/config.example.json $out/share/viewport/config.example.json

    install -Dm0644 data/portal-share/xdg-desktop-portal/portals/viewport.portal \
      $out/share/xdg-desktop-portal/portals/viewport.portal
    install -Dm0644 data/portal-config/xdg-desktop-portal/viewport-portals.conf \
      $out/share/xdg-desktop-portal/viewport-portals.conf
    install -Dm0644 data/systemd/user/viewport-session.target \
      $out/lib/systemd/user/viewport-session.target
    install -Dm0644 data/viewport.desktop \
      $out/share/wayland-sessions/viewport.desktop
    install -Dm0644 docs/viewport.1 \
      $out/share/man/man1/viewport.1

    wrapProgram $out/bin/viewport \
      --set VIEWPORT_SHELL_BACKEND ${shellBackend} \
      --suffix PATH : ${lib.makeBinPath [ xwayland ]}
  ''
  + lib.optionalString (shellBackend == "chromium") ''
    wrapProgram $out/bin/viewport-shell-chromium \
      --set-default VIEWPORT_CHROMIUM_BIN ${
        if chromiumBin != null then lib.escapeShellArg chromiumBin else lib.getExe chromium
      }
  ''
  + lib.optionalString (shellBackend == "servoshell") ''
    wrapProgram $out/bin/viewport-shell-servoshell \
      --set-default VIEWPORT_SERVOSHELL_BIN ${lib.getExe' servo "servoshell"}
  '';

  # Patch RUNPATH on the unwrapped ELF binary after shrink-rpath so dlopen()
  # finds Vulkan/EGL/GBM/Wayland/PAM without leaking LD_LIBRARY_PATH to child apps.
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath dlopenLibraries} $out/bin/.viewport-wrapped
  ''
  + lib.optionalString (shellBackend == "webkitgtk") ''
    wrapGApp $out/bin/viewport-shell-gtk
  '';

  # Tests require a GPU for renderer checks and a live socket/display for
  # compositor integration checks, neither of which exists in the sandbox.
  doCheck = false;

  passthru = {
    providedSessions = [ "viewport" ];
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Wayland compositor whose shell is rendered by a web engine";
    homepage = "https://github.com/codebam/viewport";
    changelog = "https://github.com/codebam/viewport/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ codebam ];
    mainProgram = "viewport";
    platforms = lib.platforms.linux;
  };
})
