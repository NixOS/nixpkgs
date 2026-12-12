{
  stdenv,
  lib,
  fetchurl,
  makeWrapper,
  xar,
  cpio,
  callPackage,
  nixosTests,
  buildFHSEnv,

  # Support pulseaudio by default
  pulseaudioSupport ? true,

  # Deprecated in favor of `targetPkgs`.
  xdgDesktopPortalSupport ? null,
  plasma6XdgDesktopPortalSupport ? null,
  lxqtXdgDesktopPortalSupport ? null,
  gnomeXdgDesktopPortalSupport ? null,
  hyprlandXdgDesktopPortalSupport ? null,
  wlrXdgDesktopPortalSupport ? null,
  xappXdgDesktopPortalSupport ? null,

  # This function can be overridden to add in extra packages
  targetPkgs ? pkgs: [ ],

  # This list can be overridden to add in extra packages
  # that are independent of the underlying package attrset
  targetPkgsFixed ? [ ],
}@args:

let
  inherit (stdenv.hostPlatform) system;

  desktopPortals = {
    gnomeXdgDesktopPortalSupport = [
      "xdg-desktop-portal-gnome"
      "xdg-desktop-portal-gtk"
    ];
    hyprlandXdgDesktopPortalSupport = [ "xdg-desktop-portal-hyprland" ];
    lxqtXdgDesktopPortalSupport = [ "lxqt.xdg-desktop-portal-lxqt" ];
    plasma6XdgDesktopPortalSupport = [ "kdePackages.xdg-desktop-portal-kde" ];
    wlrXdgDesktopPortalSupport = [ "xdg-desktop-portal-wlr" ];
    xappXdgDesktopPortalSupport = [ "xdg-desktop-portal-xapp" ];
  };

  usedPortalArgs = lib.intersectAttrs (desktopPortals // { xdgDesktopPortalSupport = null; }) args;

  enabledPortalArgs = lib.filterAttrs (_: enabled: enabled == true) usedPortalArgs;

  enabledDesktopPortals = lib.concatLists (
    lib.attrValues (lib.intersectAttrs enabledPortalArgs desktopPortals)
  );

  # Keeps the old default of `xdgDesktopPortalSupport`.
  enabledPortals =
    lib.optional (
      if xdgDesktopPortalSupport != null then xdgDesktopPortalSupport else enabledDesktopPortals != [ ]
    ) "xdg-desktop-portal"
    ++ enabledDesktopPortals;

  warnAboutPortalArgs =
    let
      names = lib.concatStringsSep ", " (lib.attrNames usedPortalArgs);
      portals = lib.concatMapStringsSep " " (portal: "pkgs.${portal}") enabledPortals;
    in
    lib.warnIf (usedPortalArgs != { }) (
      if enabledPortals == [ ] then
        "zoom-us: drop ${names}, which will be removed in 27.11"
      else
        "zoom-us: replace ${names}, which will be removed in 27.11, with targetPkgs = pkgs: [ ${portals} ];"
    );

  # Zoom versions are released at different times per platform and often with different versions.
  # We write them on three lines like this (rather than using {}) so that the updater script can
  # find where to edit them.
  versions.aarch64-darwin = "7.2.5.90525";

  # This is the fallback version so that evaluation can produce a meaningful result.
  versions.x86_64-linux = "7.2.5.6661";

  srcs = {
    aarch64-darwin = fetchurl {
      url = "https://zoom.us/client/${versions.aarch64-darwin}/zoomusInstallerFull.pkg?archType=arm64";
      name = "zoomusInstallerFull.pkg";
      hash = "sha256-TCbr7YvSnOJYrJ2+Dysyf60KBzQkbqWIM5osxf0QUz4=";
    };
    x86_64-linux = fetchurl {
      url = "https://zoom.us/client/${versions.x86_64-linux}/zoom_x86_64.pkg.tar.xz";
      hash = "sha256-naN/ZvmLt2VyPCzzPifx7FGqhh9walTOzLeP7zQUglw=";
    };
  };

  unpacked = stdenv.mkDerivation {
    pname = "zoom";
    version = versions.${system} or versions.x86_64-linux;

    src = srcs.${system} or srcs.x86_64-linux;

    dontUnpack = stdenv.hostPlatform.isLinux;
    unpackPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
      xar -xf $src
      zcat < zoomus.pkg/Payload | cpio -i
    '';

    # Note: In order to uncover missing libraries
    # on x86_64-linux, add "pkgs" to this file's arguments
    # (at the top of this file), then add these attributes here:
    # > buildInputs = linuxGetDependencies pkgs;
    # > dontAutoPatchelf = true;
    # > dontWrapQtApps = true;
    # > preFixup = ''
    # >   addAutoPatchelfSearchPath $out/opt/zoom
    # >   autoPatchelf $out/opt/zoom/{cef,Qt,*.so*,aomhost,zoom,zopen,ZoomLauncher,ZoomWebviewHost}
    # > '';
    # ...and finally "pkgs.autoPatchelfHook"
    # to `nativeBuildInputs` right below.
    # Then build `zoom-us.unpacked`:
    # `autoPatchelfHook` will report missing library files.
    nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
      makeWrapper
      xar
      cpio
    ];

    installPhase = ''
      runHook preInstall
    ''
    + (
      if stdenv.hostPlatform.isDarwin then
        ''
          mkdir -p $out/Applications
          cp -R zoom.us.app $out/Applications/
        ''
      else
        ''
          mkdir $out
          tar -C $out -xf $src
          mv $out/usr/* $out/
        ''
    )
    + ''
      runHook postInstall
    '';

    postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeWrapper $out/Applications/zoom.us.app/Contents/MacOS/zoom.us $out/bin/zoom
    '';

    dontPatchELF = true;

    passthru.updateScript = ./update.sh;
    passthru.tests = nixosTests.zoom-us;

    meta = {
      homepage = "https://zoom.us/";
      changelog = "https://support.zoom.com/hc/en/article?id=zm_kb&sysparm_article=KB0061222";
      description = "zoom.us video conferencing application";
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      license = lib.licenses.unfree;
      platforms = lib.attrNames srcs;
      maintainers = with lib.maintainers; [
        philiptaron
        ryan4yin
      ];
      mainProgram = "zoom";
    };
  };

  # linux definitions

  linuxGetDependencies =
    pkgs:
    [
      pkgs.alsa-lib
      pkgs.atk
      pkgs.cairo
      pkgs.cups
      pkgs.dbus
      pkgs.expat
      pkgs.fontconfig
      pkgs.freetype
      pkgs.glib
      pkgs.gtk3
      pkgs.ibus
      pkgs.libGL
      pkgs.libGLU
      pkgs.libatomic_ops
      pkgs.libdrm
      pkgs.libgbm
      pkgs.libice
      pkgs.libkrb5
      pkgs.libsm
      pkgs.libva
      pkgs.libxi
      pkgs.libxkbcommon
      pkgs.libxslt
      pkgs.mesa-demos
      pkgs.nspr
      pkgs.nss
      pkgs.pango
      pkgs.pciutils
      pkgs.pipewire
      pkgs.qt6.qtbase
      pkgs.qt6.qtdeclarative
      pkgs.stdenv.cc.cc.lib # only libstdc++, libatomic and libgomp are needed at runtime
      pkgs.udev
      pkgs.util-linux.lib # provides libuuid.so.1, which Zoom 7.2 links against
      pkgs.wayland
      pkgs.libx11
      pkgs.libxcomposite
      pkgs.libxdamage
      pkgs.libxext
      pkgs.libxfixes
      pkgs.libxrandr
      pkgs.libxrender
      pkgs.libxtst
      pkgs.libxshmfence
      pkgs.libxcb
      pkgs.libxcb-util
      pkgs.libxcb-cursor
      pkgs.libxcb-image
      pkgs.libxcb-keysyms
      pkgs.libxcb-render-util
      pkgs.libxcb-wm
      pkgs.zlib
      pkgs.zstd
    ]
    ++ lib.optionals pulseaudioSupport [
      pkgs.libpulseaudio
      pkgs.pulseaudio
    ]
    ++ warnAboutPortalArgs (
      map (portal: lib.getAttrFromPath (lib.splitString "." portal) pkgs) enabledPortals
    )
    ++ targetPkgs pkgs
    ++ targetPkgsFixed;

in
if !stdenv.hostPlatform.isLinux then
  unpacked
else
  # We add the `unpacked` zoom archive to the FHS env and also bind-mount its `/opt` directory.
  # This should assist Zoom in finding all its files in the places where it expects them to be.
  buildFHSEnv {
    inherit (unpacked) pname version;

    targetPkgs = pkgs: (linuxGetDependencies pkgs) ++ [ unpacked ];
    extraPreBwrapCmds = "unset QT_PLUGIN_PATH";
    extraBwrapArgs = [ "--ro-bind ${unpacked}/opt /opt" ];
    profile = ''
      if [ -z "''${OCL_ICD_VENDORS+x}" ] && [ -z "''${OPENCL_VENDOR_PATH+x}" ] && [ ! -d /etc/OpenCL/vendors ] && [ -d /run/opengl-driver/etc/OpenCL/vendors ]; then
        export OCL_ICD_VENDORS=/run/opengl-driver/etc/OpenCL/vendors
      fi
    '';
    runScript = "/opt/zoom/ZoomLauncher";

    extraInstallCommands = ''
      cp -Rt $out/ ${unpacked}/share
      substituteInPlace \
          $out/share/applications/Zoom.desktop \
          --replace-fail Exec={/usr/bin/,}zoom

      # Backwards compatibility: we also call it zoom-us
      ln -s $out/bin/{zoom,zoom-us}
    '';

    passthru = unpacked.passthru // {
      inherit unpacked;
    };
    inherit (unpacked) meta;
  }
