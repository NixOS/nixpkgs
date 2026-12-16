{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  unzip,
  buildFHSEnv,
  writeShellScript,
}:
let
  version = "52.0.1.0";

  ffmpeg = fetchurl {
    url = "https://github.com/nwjs-ffmpeg-prebuilt/nwjs-ffmpeg-prebuilt/releases/download/0.121.0/0.121.0-linux-x64.zip";
    hash = "sha256-OPycQvUo2kjOwrINxz/BCaAJXq0V4j1irUfiD3WtCrY=";
  };

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "slimjet-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://www.slimjetbrowser.com/release/slimjet_amd64.deb";
      hash = "sha256-vtHHVTiQ0gfS9YUyprR9s3heWtShbJb7JTLBMi+x5fM=";
    };

    nativeBuildInputs = [
      dpkg
      unzip
    ];

    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions";

    installPhase = ''
      mkdir -p $out
      cp -r opt $out/opt
      # The Linux build ships without H.264/AAC/MP3 decoders. Replace libffmpeg.so with the
      # nwjs-ffmpeg-prebuilt build matching Slimjet's Chromium major (52.0.x = Chromium 158).
      chmod u+w $out/opt/slimjet
      unzip -o -q ${ffmpeg} libffmpeg.so -d $out/opt/slimjet
      [ -d usr/share ] && cp -r usr/share $out/share || mkdir -p $out/share
    '';
  };
in
buildFHSEnv {
  name = "slimjet";

  # Not the vendor launcher (flashpeak-slimjet): it insists slimjet-sandbox be setuid root and otherwise asks for sudo/su.
  # Run the browser binary directly with the launcher's library path; Chromium then uses its user-namespace sandbox.
  runScript = writeShellScript "slimjet-run" ''
    export LD_LIBRARY_PATH="/opt/slimjet:/opt/slimjet/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export SLIMJET_WRAPPER=/opt/slimjet/flashpeak-slimjet
    export SLIMJET_DESKTOP=slimjet.desktop
    export SLIMJET_VERSION_EXTRA=stable
    export GNOME_DISABLE_CRASH_DIALOG=SET_BY_FLASHPEAK_SLIMJET
    exec -a /opt/slimjet/flashpeak-slimjet /opt/slimjet/slimjet "$@"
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
    ln -s ${unwrapped}/opt/slimjet $out/opt/slimjet
  '';

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    for f in ${unwrapped}/share/applications/*.desktop; do
      install -Dm444 "$f" $out/share/applications/$(basename "$f")
      sed -i -E -e 's|^Exec=[^ ]+|Exec=slimjet|' -e 's|^Icon=.*|Icon=slimjet|' $out/share/applications/$(basename "$f")
    done
    install -Dm444 ${unwrapped}/opt/slimjet/product_logo_256.png $out/share/icons/hicolor/256x256/apps/slimjet.png
  '';

  meta = {
    description = "Slimjet web browser";
    homepage = "https://www.slimjet.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "slimjet";
  };
}
