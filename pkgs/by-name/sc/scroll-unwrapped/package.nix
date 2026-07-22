{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  nixosTests,
  # Sway deps:
  swaybg,
  pkg-config,
  meson,
  ninja,
  wayland-scanner,
  scdoc,
  libGL,
  wayland,
  libxkbcommon,
  pcre2,
  json_c,
  libevdev,
  pango,
  cairo,
  libinput,
  gdk-pixbuf,
  librsvg,
  wayland-protocols,
  libdrm,
  evdev-proto,
  libxcb-wm,
  # Scroll-specific:
  glslang,
  hwdata,
  lua54Packages,
  vulkan-loader,
  xwayland,
  seatd,
  lcms,
  libdisplay-info,
  libxcb-render-util,
  libxcb-errors,
  libliftoff,
  libgbm,
  readline,
  # Used by the NixOS module:
  isNixOS ? false,
  enableXWayland ? true,
  systemdSupport ? lib.meta.availableOn stdenv.hostPlatform systemd,
  systemd,
  trayEnabled ? systemdSupport,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "scroll-unwrapped";
  version = "1.12.22";

  __structuredAttrs = true;
  strictDeps = true;

  inherit
    enableXWayland
    isNixOS
    systemdSupport
    trayEnabled
    ;
  src = fetchFromGitHub {
    owner = "dawsers";
    repo = "scroll";
    tag = finalAttrs.version;
    hash = "sha256-nG49it/WSl0q1j8EjB9g16xFbGuJziTtx8/G61GdPik=";
  };

  patches = [
    (replaceVars ./fix-paths.patch {
      inherit swaybg;
    })

    ./load-configuration-from-etc.patch

    # scroll already includes the LIBINPUT_CONFIG_SCROLL_CIRCULAR patch
  ]
  ++ lib.optionals (!finalAttrs.isNixOS) [
    # References to /nix/store/... will get GC'ed which causes problems when
    # copying the default configuration:
    ./scroll-config-no-nix-store-references.patch
  ]
  ++ lib.optionals finalAttrs.isNixOS [
    # Use /run/current-system/sw/share and /etc instead of /nix/store
    # references:
    ./scroll-config-nixos-paths.patch
  ];

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
    scdoc
    glslang
    lcms
    hwdata
    libliftoff
  ];

  buildInputs = [
    libGL
    wayland
    libxkbcommon
    pcre2
    json_c
    libevdev
    pango
    cairo
    libinput
    gdk-pixbuf
    librsvg
    wayland-protocols
    libdrm
    lua54Packages.lua
    vulkan-loader
    xwayland
    seatd
    lcms
    libdisplay-info
    libxcb-render-util
    libxcb-errors
    libliftoff
    libgbm
    readline
    # not adding wlroots_0_20; scroll bundles its own wlroots fork
  ]
  ++ lib.optionals stdenv.hostPlatform.isFreeBSD [
    evdev-proto
  ]
  ++ lib.optionals finalAttrs.enableXWayland [
    libxcb-wm
  ];

  mesonFlags =
    let
      inherit (lib.strings) mesonBool mesonEnable mesonOption;

      # The "sd-bus-provider" meson option does not include a "none" option,
      # but it is silently ignored iff "-Dtray=disabled".  We use "basu"
      # (which is not in nixpkgs) instead of "none" to alert us if this
      # changes: https://github.com/swaywm/sway/issues/6843#issuecomment-1047288761
      # assert trayEnabled -> systemdSupport && dbusSupport;

      sd-bus-provider = if systemdSupport then "libsystemd" else "basu";
    in
    [
      (mesonOption "sd-bus-provider" sd-bus-provider)
      (mesonEnable "tray" finalAttrs.trayEnabled)
      (mesonBool "werror" false)
      (mesonOption "c_args" "-Wno-error=maybe-uninitialized")
      (mesonEnable "wlroots:xwayland" finalAttrs.enableXWayland)
    ];

  passthru.tests.basic = nixosTests.scroll;

  meta = {
    description = "Sway fork with a scrolling tiling layout";
    longDescription = ''
      Scroll is a Wayland compositor forked from Sway. The main difference is
      scroll only supports a scrolling layout similar to PaperWM.
      scroll works very similarly to hyprscroller and is mostly compatible with
      Sway configurations aside from the window layout. It adds some features
      such as animations, overview and jump modes, Lua scripting, trails and
      trailmarks or pinning windows.
    '';
    homepage = "https://github.com/dawsers/scroll";
    changelog = "https://github.com/dawsers/scroll/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
    maintainers = with lib.maintainers; [ olimoli ];
    mainProgram = "scroll";
  };
})
