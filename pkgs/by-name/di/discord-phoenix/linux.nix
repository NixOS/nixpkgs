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

  installPayload = ''
    mkdir -p "$app"
    brotli -dc "$src" | tar -xf - --strip-components=1 -C "$app" files
    # Some releases name the host after the channel launcher
    if [[ ! -x "$app/bin/discord-phoenix" ]]; then
      test -x "$app/bin/${launcher}"
      ln -s "${launcher}" "$app/bin/discord-phoenix"
    fi
  '';
  appId = "com.discord.libdiscord";
  desktopItem = makeDesktopItem {
    name = if isDefault then appId else pname;
    inherit desktopName;
    genericName = "Instant Messenger";
    exec = "${pname} %u";
    icon = if isAarch64 then appId else "internet-chat";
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
    ${lib.optionalString isAarch64 ''
      ln -s "$app/share/icons" "$out/share/icons"
    ''}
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
        export GIO_EXTRA_MODULES=/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
      '';
      # Mount points under the read-only /usr for non-NixOS hosts
      extraBuildCommands = ''
        mkdir -p "$out/usr/share/fonts"
        touch "$out/usr/lib64/os-release"
      '';
      extraBwrapArgs = [
        "--ro-bind-try /etc/timezone /etc/timezone"
        "--ro-bind-try /usr/share/fonts /usr/share/fonts"
        "--ro-bind-try /usr/lib/os-release /usr/lib64/os-release"
      ];
      targetPkgs =
        p:
        let
          runtime = runtimeFor p;
        in
        runtime.libraries
        ++ runtime.plugins
        ++ runtime.tools
        ++ [
          p.mesa
          p.tzdata.out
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
      buildInputs = runtime.libraries ++ runtime.plugins;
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
          ${wrapperArgs} \
          --suffix PATH : ${lib.makeBinPath runtime.tools}
      '';
    }
  );
in
if useFHSEnv then fhs else native
