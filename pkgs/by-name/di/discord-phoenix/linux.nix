{
  lib,
  stdenv,
  stdenvNoCC,
  pkgs,
  buildFHSEnv,
  brotli,
  autoPatchelfHook,
  addDriverRunpath,
  wrapGAppsHook3,
  makeDesktopItem,
  makeShellWrapper,
  mesa,
  patchelf,
  runCommand,
  shared-mime-info,
  common,
  payloadAttrs,
  desktopName,
  launcher,
  commandLineArgs,
  wrapperArgs,
  useFHSEnv,
}:

let
  inherit (stdenv.hostPlatform) isAarch64;
  inherit (addDriverRunpath) driverLink;
  inherit (common) pname;
  isDefault = pname == "discord-phoenix";
  appId = "com.discord.libdiscord";
  desktopId = if isDefault then appId else pname;

  # The FHS root hides the host's themes, fonts and spelling dictionaries
  hostData = [
    "cursors"
    "fonts"
    "hunspell"
    "icons"
    "myspell"
    "pixmaps"
  ];

  installPayload = ''
    mkdir -p "$app"
    brotli -dc "$src" | tar -xf - --strip-components=1 -C "$app" files
    # Some releases name the host after the channel launcher
    if [[ ! -x "$app/bin/discord-phoenix" ]]; then
      test -x "$app/bin/${launcher}"
      ln -s "${launcher}" "$app/bin/discord-phoenix"
    fi
  ''
  + lib.optionalString (!isAarch64) ''
    # x64 embeds the ARM distro's 256px icon alongside other PNGs of that size
    iconDir="$app/share/icons/hicolor/256x256/apps"
    mkdir -p "$iconDir"
    ${pkgs.buildPackages.python3.interpreter} - "$app/bin/discord-phoenix" "$iconDir/${desktopId}.png" <<'PY'
    import hashlib
    import mmap
    import re
    import sys
    from pathlib import Path

    icon_hash = "dcc1ecc14eef35bd1e518b9e1e1aaa0babe60bdf462d69d53de94d1b02f2d0fd"
    header = rb"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR" + (256).to_bytes(4, "big") * 2
    with open(sys.argv[1], "rb") as f, mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ) as host:
        for match in re.finditer(header + rb".*?IEND\xaeB\x60\x82", host, re.DOTALL):
            png = match[0]
            if hashlib.sha256(png).hexdigest() == icon_hash:
                Path(sys.argv[2]).write_bytes(png)
                break
        else:
            sys.exit("Discord Phoenix icon not found")
    PY
  '';
  desktopItem = makeDesktopItem {
    name = desktopId;
    inherit desktopName;
    genericName = "Instant Messenger";
    exec = "${pname} %u";
    icon = if isAarch64 then appId else desktopId;
    mimeTypes = [ "x-scheme-handler/discord" ];
    startupWMClass = appId;
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };
  installDesktop = ''
    mkdir -p "$out/share"
    ln -s ${desktopItem}/share/applications "$out/share/applications"
    ${
      if isDefault then
        ''
          ln -s "$app/share/doc" "$out/share/doc"
        ''
      else
        ''
          mkdir -p "$out/share/doc"
          ln -s "$app/share/doc" "$out/share/doc/${pname}"
        ''
    }
    ln -s "$app/share/icons" "$out/share/icons"
  '';

  runtimeFor =
    p:
    with p;
    let
      linked = [
        alsa-lib
        at-spi2-core
        cairo
        cups.lib
        dbus.lib
        expat
        libgbm
        libx11
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        nspr
        nss
        pango
        systemdLibs
      ];
      # Loaded at runtime by the host, media process and CEF helpers
      dlopen = [
        curl.out
        fontconfig
        gdk-pixbuf
        glib # The video codec probe opens GLib and GObject by name
        # Phoenix opens libgstva and libgstapp by name during video playback
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-plugins-base
        gst_all_1.gstreamer
        gtk3
        krb5.lib
        libglvnd
        # Also linked by the media engine, but CEF loads it by name
        libpulseaudio
        libva
        libxcb # The host opens XCB independently of CEF
        libxcursor
        pciutils # CEF loads libpci.so.3, not the lspci command
        pipewire
        speechd-minimal
        vulkan-loader
        wayland
      ];
      plugins = [
        glib-networking
        gst_all_1.gst-libav
        gst_all_1.gst-plugins-good
      ];
    in
    {
      inherit dlopen plugins;
      libraries = linked ++ dlopen;
      tools = [
        xdg-utils
        zenity
      ];
    };

  fhs = buildFHSEnv (
    finalAttrs:
    let
      attrs = payloadAttrs finalAttrs;
      payload = runCommand attrs.name (attrs // { nativeBuildInputs = [ brotli ]; }) ''
        app="$out"
        ${installPayload}
      '';
    in
    common
    // {
      passthru = common.passthru // {
        inherit payload;
        tests.noFHSEnv = native;
      };
      runScript = lib.escapeShellArgs ([ "${payload}/bin/discord-phoenix" ] ++ commandLineArgs);
      profile = ''
        # iana-time-zone reads only the first link, not buildFHSEnv's indirection
        if [[ -L /.host-etc/localtime ]]; then
          ln -sfn "$(readlink /.host-etc/localtime)" /etc/localtime
        fi
        export TZDIR=/usr/share/zoneinfo
        # Keep dconf's giomodule.cache separate from glib-networking's
        export GIO_EXTRA_MODULES=${pkgs.dconf.lib}/lib/gio/modules:/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
      '';
      # Mount points under the read-only /usr for non-NixOS hosts
      extraBuildCommands = ''
        for dir in ${lib.escapeShellArgs hostData}; do
          mkdir -p "$out/usr/share/$dir"
        done
        touch "$out/usr/lib64/os-release"
      '';
      extraBwrapArgs = [
        "--ro-bind-try /etc/timezone /etc/timezone"
        "--ro-bind-try /usr/lib/os-release /usr/lib64/os-release"
      ]
      ++ map (dir: "--ro-bind-try /usr/share/${dir} /usr/share/${dir}") hostData;
      targetPkgs =
        p:
        let
          runtime = runtimeFor p;
        in
        runtime.libraries
        ++ runtime.plugins
        ++ runtime.tools
        ++ [
          # CEF uses GSettings for desktop preferences and proxy discovery
          p.gsettings-desktop-schemas
          p.mesa
          p.shared-mime-info
          p.tzdata.out
          p.xkeyboard-config
        ];
      extraInstallCommands = ''
        app=${payload}
        ${installDesktop}
      '';
    }
  );

  runtime = runtimeFor pkgs;
  nativePayload =
    finalAttrs:
    stdenv.mkDerivation (
      payloadAttrs finalAttrs
      // {
        strictDeps = true;
        dontUnpack = true;
        dontStrip = true;
        nativeBuildInputs = [
          autoPatchelfHook
          brotli
          patchelf
        ];
        buildInputs = runtime.libraries ++ [ stdenv.cc.cc.lib ];
        autoPatchelfFlags = [ "--preserve-origin" ];
        appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") runtime.dlopen ++ [
          "${driverLink}/lib"
        ];
        installPhase = ''
          runHook preInstall
          app="$out"
          ${installPayload}
          # The sandboxed helper loads OpenH264 from a memfd without a runpath
          helper="$app/lib/discord-phoenix/discord-openh264-helper"
          if [[ -x "$helper" ]]; then
            patchelf --add-needed libstdc++.so.6 "$helper"
          fi
          runHook postInstall
        '';
      }
    );

  native = stdenvNoCC.mkDerivation (
    finalAttrs:
    let
      payload = nativePayload finalAttrs;
    in
    common
    // {
      passthru = common.passthru // {
        inherit payload;
      };
      strictDeps = true;
      dontUnpack = true;
      dontWrapGApps = true;
      nativeBuildInputs = [
        makeShellWrapper
        wrapGAppsHook3
      ];
      buildInputs = runtime.dlopen ++ runtime.plugins;
      installPhase = ''
        runHook preInstall
        mkdir -p "$out/bin" "$out/opt"
        app=${payload}
        ln -s "$app" "$out/opt/${pname}"
        ${installDesktop}
        runHook postInstall
      '';
      preFixup = ''
        # Host drivers outside NixOS may need libraries outside the Nix closure
        makeShellWrapper "${payload}/bin/discord-phoenix" "$out/bin/${pname}" \
          --run '
            if [[ ! -d ${driverLink}/share/vulkan/icd.d &&
                  ! -v VK_DRIVER_FILES && ! -v VK_ICD_FILENAMES && ! -v VK_ADD_DRIVER_FILES ]]; then
              export VK_DRIVER_FILES=${mesa}/share/vulkan/icd.d
              if [[ ! -v VK_IMPLICIT_LAYER_PATH && ! -v VK_ADD_IMPLICIT_LAYER_PATH ]]; then
                export VK_ADD_IMPLICIT_LAYER_PATH=${mesa}/share/vulkan/implicit_layer.d
              fi
            fi
            if [[ ! -d ${driverLink}/share/glvnd/egl_vendor.d &&
                  ! -v __EGL_VENDOR_LIBRARY_DIRS && ! -v __EGL_VENDOR_LIBRARY_FILENAMES ]]; then
              export __EGL_VENDOR_LIBRARY_DIRS=${mesa}/share/glvnd/egl_vendor.d
            fi
            if [[ ! -d ${driverLink}/lib/dri && ! -v LIBVA_DRIVERS_PATH ]]; then
              # Keep non-Mesa drivers such as Intel iHD visible on other distros
              export LIBVA_DRIVERS_PATH=${mesa}/lib/dri:/usr/lib/dri:/usr/lib64/dri:/usr/lib/${stdenv.hostPlatform.parsed.cpu.name}-linux-gnu/dri
            fi
          ' \
          "''${gappsWrapperArgs[@]}" \
          --suffix XDG_DATA_DIRS : ${shared-mime-info}/share \
          ${wrapperArgs} \
          --suffix PATH : ${lib.makeBinPath runtime.tools}
      '';
    }
  );
in
if useFHSEnv then fhs else native
