{
  sway-unwrapped,
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  wlroots_0_20,
  swaybg,
  nixosTests,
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
sway-unwrapped.overrideAttrs (
  finalAttrs: prevAttrs: {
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

    nativeBuildInputs = prevAttrs.nativeBuildInputs ++ [
      glslang
      lcms
      hwdata
      libliftoff
    ];

    buildInputs =
      # scroll bundles its own wlroots fork
      (lib.remove (wlroots_0_20.override { inherit (finalAttrs) enableXWayland; }) prevAttrs.buildInputs)
      ++ [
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
      ];

    mesonFlags = prevAttrs.mesonFlags ++ [
      (lib.mesonOption "c_args" "-Wno-error=maybe-uninitialized")
      (lib.mesonEnable "wlroots:xwayland" finalAttrs.enableXWayland)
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
      changelog = "https://github.com/dawsers/scroll/releases/tag/${finalAttrs.version}";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux ++ lib.platforms.freebsd;
      maintainers = with lib.maintainers; [ olimoli ];
      mainProgram = "scroll";
    };
  }
)
