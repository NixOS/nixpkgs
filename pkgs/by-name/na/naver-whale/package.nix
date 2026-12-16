{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
}:
let
  version = "5.41.429.7-1";

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "naver-whale-unwrapped";
    inherit version;

    src = fetchurl {
      url = "https://repo.whale.naver.com/stable/deb/pool/main/n/naver-whale-stable/naver-whale-stable_${version}_amd64.deb";
      hash = "sha256-OE8zTgIqgJazGWH4QE4jr7y5QcJ+yRAuUUKCr1RVVt4=";
    };

    nativeBuildInputs = [ dpkg ];

    dontConfigure = true;
    dontBuild = true;
    dontFixup = true; # vendor binaries kept as they are

    # whale-sandbox is setuid in the deb; the build sandbox can't set that, so unpack without modes
    # (Chromium then uses its user-namespace sandbox, which works inside the FHS env).
    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions";

    installPhase = ''
      mkdir -p $out
      cp -r opt $out/opt
      [ -d usr/share ] && cp -r usr/share $out/share || mkdir -p $out/share
    '';
  };
in
buildFHSEnv {
  name = "naver-whale";
  runScript = "/opt/naver/whale/naver-whale";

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
    ln -s ${unwrapped}/opt/naver $out/opt/naver
  '';

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    for f in ${unwrapped}/share/applications/*.desktop; do
      install -Dm444 "$f" $out/share/applications/$(basename "$f")
      sed -i -E 's|^Exec=[^ ]+|Exec=naver-whale|' $out/share/applications/$(basename "$f")
    done
    for s in 16 24 32 48 64 128 256; do
      i=${unwrapped}/opt/naver/whale/product_logo_$s.png
      [ -f $i ] && install -Dm444 $i $out/share/icons/hicolor/''${s}x''${s}/apps/naver-whale.png
    done
  '';

  meta = {
    description = "Naver Whale web browser";
    homepage = "https://whale.naver.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "naver-whale";
  };
}
