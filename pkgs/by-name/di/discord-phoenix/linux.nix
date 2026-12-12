{
  lib,
  stdenv,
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
  pname,
  version,
  src,
  passthru,
  meta,
  desktopName,
  launcher,
  commandLineArgs,
  wrapperArgs,
  useFHSEnv,
}:

let
  inherit (stdenv.hostPlatform) isAarch64;
  inherit (addDriverRunpath) driverLink;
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
    name = if pname == "discord-phoenix" then appId else pname;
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
      if pname == "discord-phoenix" then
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
    p: with p; {
      linked = [
        alsa-lib
        at-spi2-core
        cairo
        cups.lib
        dbus.lib
        expat
        glib
        libgbm
        libx11
        libxcb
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
        # Phoenix opens libgstapp-1.0.so.0 by name during video playback
        gst_all_1.gst-plugins-base
        gst_all_1.gstreamer
        gtk3
        krb5.lib
        libglvnd
        # Also linked by the media engine, but CEF loads it by name
        libpulseaudio
        libva
        libxcursor
        pciutils
        pipewire
        speechd-minimal
        vulkan-loader
        wayland
      ];
      gioModules = [ glib-networking ];
      gstPlugins = with gst_all_1; [
        gst-libav
        gst-plugins-bad
        gst-plugins-good
      ];
      tools = [
        pciutils
        xdg-utils
        zenity
      ];
    };
  common = {
    inherit
      pname
      version
      src
      passthru
      meta
      ;
  };
in
if useFHSEnv then
  buildFHSEnv (
    finalAttrs:
    let
      payload =
        runCommand "${finalAttrs.pname}-payload-${finalAttrs.version}"
          {
            # Keep channel-specific allowUnfreePredicate rules effective
            inherit (finalAttrs) pname version src;
            meta = { inherit (meta) license platforms sourceProvenance; };
            nativeBuildInputs = [ brotli ];
          }
          ''
            app="$out"
            ${installPayload}
          '';
    in
    common
    // {
      passthru = passthru // {
        inherit payload;
      };
      runScript = lib.escapeShellArgs ([ "${payload}/bin/discord-phoenix" ] ++ commandLineArgs);
      profile = ''
        export GIO_EXTRA_MODULES=/usr/lib/gio/modules''${GIO_EXTRA_MODULES:+:$GIO_EXTRA_MODULES}
      '';
      targetPkgs =
        p:
        let
          runtime = runtimeFor p;
        in
        runtime.linked
        ++ runtime.dlopen
        ++ runtime.gioModules
        ++ runtime.gstPlugins
        ++ runtime.tools
        ++ [ p.mesa ];
      extraInstallCommands = ''
        app=${payload}
        ${installDesktop}
      '';
    }
  )
else
  let
    runtime = runtimeFor pkgs;
  in
  stdenv.mkDerivation (
    common
    // {
      strictDeps = true;
      dontUnpack = true;
      dontStrip = true;
      dontWrapGApps = true;
      nativeBuildInputs = [
        autoPatchelfHook
        brotli
        makeShellWrapper
        patchelf
        wrapGAppsHook3
      ];
      buildInputs =
        runtime.linked
        ++ runtime.dlopen
        ++ runtime.gioModules
        ++ runtime.gstPlugins
        ++ [ stdenv.cc.cc.lib ];
      autoPatchelfFlags = [ "--preserve-origin" ];
      appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") runtime.dlopen ++ [
        "${driverLink}/lib"
      ];
      installPhase = ''
        runHook preInstall
        app="$out/opt/${pname}"
        ${installPayload}
        # The sandboxed helper loads OpenH264 from a memfd without a runpath
        helper="$app/lib/discord-phoenix/discord-openh264-helper"
        if [[ -x "$helper" ]]; then
          patchelf --add-needed libstdc++.so.6 "$helper"
        fi
        ${installDesktop}
        runHook postInstall
      '';
      preFixup = ''
        mkdir -p "$out/bin"
        # Host drivers outside NixOS may need libraries outside the Nix closure
        makeShellWrapper "$out/opt/${pname}/bin/discord-phoenix" "$out/bin/${pname}" \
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
              export LIBVA_DRIVERS_PATH=${mesa}/lib/dri
            fi
          ' \
          "''${gappsWrapperArgs[@]}" \
          ${wrapperArgs} \
          --suffix PATH : ${lib.makeBinPath runtime.tools}
      '';
    }
  )
