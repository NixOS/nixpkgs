{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
  writeShellScript,
}:
let
  version = "159.0.8350-0";

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "srware-iron-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://www.srware.net/downloads/iron64.deb";
      hash = "sha256-hTCbVzpFjN25dBJjRBNnsI2CZNiOK0oym8J9EISfjq8=";
    };

    nativeBuildInputs = [ dpkg ];

    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions";

    installPhase = ''
      mkdir -p $out/opt $out/share
      cp -r usr/share/iron $out/opt/iron
      cp -r usr/share/pixmaps usr/share/applications $out/share/
    '';
  };
in
buildFHSEnv {
  name = "srware-iron";

  # Not the vendor launcher (chrome-wrapper): it writes a chromium-devel.desktop into the home directory.
  # Iron identifies itself as plain Chromium, so without these two it would share ~/.config/chromium and the Dock icon
  # with the real Chromium: its own profile directory, and CHROME_DESKTOP, which becomes the window's app id.
  runScript = writeShellScript "srware-iron-run" ''
    export LD_LIBRARY_PATH="/opt/iron''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export CHROME_WRAPPER=srware-iron CHROME_DESKTOP=srware-iron.desktop
    export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/nonexistent/no-system-bus
    exec /opt/iron/chrome --user-data-dir="''${XDG_CONFIG_HOME:-$HOME/.config}/srware-iron" --class=srware-iron "$@"
  '';

  targetPkgs =
    p: with p; [
      glib
      gtk3
      gtk4
      pango
      cairo
      gdk-pixbuf
      atk
      at-spi2-atk
      at-spi2-core
      harfbuzz
      nss
      nspr
      expat
      dbus
      cups
      alsa-lib
      libpulseaudio
      systemdLibs
      libdrm
      mesa
      libgbm
      libGL
      vulkan-loader
      libva
      libxkbcommon
      fontconfig
      freetype
      zlib
      stdenv.cc.cc.lib
      util-linux
      libxshmfence
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxcb
      libxcursor
      libxi
      libxrender
      libxtst
      xdg-utils
      coreutils
      bash
    ];

  extraBuildCommands = ''
    mkdir -p $out/opt
    ln -s ${unwrapped}/opt/iron $out/opt/iron
  '';

  extraInstallCommands = ''
    install -Dm444 ${unwrapped}/share/applications/iron.desktop $out/share/applications/srware-iron.desktop
    sed -i -E -e 's|^Exec=.*|Exec=srware-iron %U|' -e 's|^Icon=.*|Icon=srware-iron|' -e '/^Type=/a StartupWMClass=srware-iron' $out/share/applications/srware-iron.desktop
    install -Dm444 ${unwrapped}/share/pixmaps/iron_product_logo.png $out/share/icons/hicolor/48x48/apps/srware-iron.png
  '';

  meta = {
    description = "SRWare Iron web browser";
    homepage = "https://www.srware.net/iron/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "srware-iron";
  };
}
