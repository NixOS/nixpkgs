{
  lib,
  buildFHSEnv,
  makeDesktopItem,
  horizon-launcher-unwrapped,

  extraPkgs ? pkgs: [ ],
  extraProfile ? "",
}:

let
  unwrapped = horizon-launcher-unwrapped;

  desktopItem = makeDesktopItem {
    name = "horizon-launcher";
    desktopName = "Horizon";
    genericName = "Game launcher";
    comment = "Install, prepare and play Horizon, Minecraft: Java Edition rewritten in Rust";
    exec = "horizon-launcher";
    icon = "horizon";
    categories = [ "Game" ];
    startupWMClass = "horizon-launcher";
  };
in
# The launcher downloads prebuilt game binaries and a Java runtime, and builds
# native mods with a downloaded Rust toolchain plus the system C compiler and
# pkg-config. All of these expect a conventional FHS layout.
buildFHSEnv {
  pname = "horizon-launcher";
  inherit (unwrapped) version;

  targetPkgs =
    pkgs:
    with pkgs;
    [
      # Windowing, graphics, Vulkan, Wayland, X11
      vulkan-loader
      libglvnd
      wayland
      libxkbcommon
      libx11
      libxcb
      libxcursor
      libxext
      libxi
      libxrandr
      libxrender
      libxxf86vm

      # Audio, controllers, and their headers for native mod builds
      udev
      udev.dev
      alsa-lib
      alsa-lib.dev

      # Desktop integration, fonts, keyring
      fontconfig
      freetype
      dbus
      xdg-utils
      procps

      # Mojang's Java runtime
      zlib
      libxtst

      gamemode

      # Native mod builds
      gcc
      glibc.dev
      pkg-config
    ]
    ++ extraPkgs pkgs;

  runScript = lib.getExe unwrapped;

  profile = ''
    # nixpkgs owns updates; the launcher already detects /nix/store, this makes it explicit.
    export HORIZON_LAUNCHER_NO_SELF_UPDATE=1
    # Shortcuts the launcher writes should call the stable PATH name, not a store path.
    export HORIZON_LAUNCHER_DESKTOP_EXEC="''${HORIZON_LAUNCHER_DESKTOP_EXEC:-horizon-launcher}"
    export PKG_CONFIG_PATH="/usr/lib/pkgconfig:/usr/share/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  ''
  + extraProfile;

  extraInstallCommands = ''
    install -Dm444 ${desktopItem}/share/applications/horizon-launcher.desktop -t $out/share/applications
    mkdir -p $out/share/icons
    cp -r ${unwrapped.src}/packaging/icons/hicolor $out/share/icons/
  '';

  passthru = { inherit unwrapped; };

  meta = unwrapped.meta // {
    description = "Launcher for Horizon, Minecraft: Java Edition rewritten in Rust";
  };
}
