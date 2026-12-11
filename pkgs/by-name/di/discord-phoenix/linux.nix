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
  runCommand,
  pname,
  version,
  src,
  passthru,
  meta,
  useFHSEnv,
}:

let
  inherit (stdenv.hostPlatform) isAarch64;
  launcher = if isAarch64 then "DiscordDevelopment" else "Discord";
  host = if isAarch64 then "DiscordDevelopment" else "discord-phoenix";
  installPayload = ''
    mkdir -p "$app"
    brotli -dc "$src" | tar -xf - --strip-components=1 -C "$app" files
    test -x "$app/bin/${host}"
  '';
  payload =
    runCommand "${pname}-payload-${version}"
      {
        inherit pname version src;
        meta = { inherit (meta) license platforms sourceProvenance; };
        nativeBuildInputs = [ brotli ];
      }
      ''
        app="$out"
        ${installPayload}
        test -x "$app/${launcher}"
      '';
  appId = "com.discord.libdiscord";
  desktopItem = makeDesktopItem {
    name = appId;
    desktopName = "Discord Phoenix";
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
    ln -s "$app/share/doc" "$out/share/doc"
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
        libpulseaudio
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
        gst_all_1.gstreamer
        gtk3
        krb5.lib
        libglvnd
        libva
        libxcursor
        pciutils
        pipewire
        speechd-minimal
        vulkan-loader
        wayland
      ];
      gstPlugins = with gst_all_1; [
        gst-libav
        gst-plugins-bad
        gst-plugins-base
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
      passthru
      meta
      ;
  };
in
if useFHSEnv then
  buildFHSEnv (
    common
    // {
      runScript = "${payload}/${launcher}";
      targetPkgs =
        p:
        let
          runtime = runtimeFor p;
        in
        runtime.linked ++ runtime.dlopen ++ runtime.gstPlugins ++ runtime.tools ++ [ p.mesa ];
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
      inherit src;
      strictDeps = true;
      dontUnpack = true;
      dontStrip = true;
      dontWrapGApps = true;
      nativeBuildInputs = [
        autoPatchelfHook
        brotli
        makeShellWrapper
        wrapGAppsHook3
      ];
      buildInputs = runtime.linked ++ runtime.dlopen ++ runtime.gstPlugins ++ [ stdenv.cc.cc.lib ];
      autoPatchelfFlags = [ "--preserve-origin" ];
      appendRunpaths = map (pkg: "${lib.getLib pkg}/lib") runtime.dlopen ++ [
        "${addDriverRunpath.driverLink}/lib"
      ];
      installPhase = ''
        runHook preInstall
        app="$out/opt/${pname}"
        ${installPayload}
        # The sandboxed helper loads OpenH264 from a memfd without a runpath
        find "$app" -type f -name discord-openh264-helper \
          -exec patchelf --add-needed libstdc++.so.6 {} \;
        ${installDesktop}
        runHook postInstall
      '';
      preFixup = ''
        mkdir -p "$out/bin"
        # Outside NixOS, host Vulkan drivers may depend on non-store libraries
        makeShellWrapper "$out/opt/${pname}/bin/${host}" "$out/bin/${pname}" \
          --run 'if [[ ! -d ${addDriverRunpath.driverLink}/share/vulkan/icd.d && -z $VK_ADD_DRIVER_FILES ]]; then
            export VK_ADD_DRIVER_FILES=${mesa}/share/vulkan/icd.d
          fi' \
          "''${gappsWrapperArgs[@]}" \
          --suffix PATH : ${lib.makeBinPath runtime.tools}
      '';
    }
  )
