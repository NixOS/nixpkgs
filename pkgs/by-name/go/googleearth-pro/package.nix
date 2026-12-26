{
  lib,
  stdenv,
  fetchurl,
  freetype,
  glib,
  libGL,
  libGLU,
  libsm,

  libxcomposite,
  libxi,
  libxrender,
  libx11,

  libxcb,
  sqlite,
  zlib,
  fontconfig,
  dpkg,
  libproxy,
  libxml2_13,
  gst_all_1,
  dbus,
  makeWrapper,

  cups,
  alsa-lib,

  xkeyboard-config,
  autoPatchelfHook,
  libsForQt5,
}:
let
  arch =
    if stdenv.hostPlatform.system == "x86_64-linux" then
      "amd64"
    else
      throw "Unsupported system ${stdenv.hostPlatform.system} ";
in
stdenv.mkDerivation rec {
  pname = "googleearth-pro";
  version = "7.3.7.1327";

  src = fetchurl {
    url = "https://dl.google.com/linux/earth/deb/pool/main/g/google-earth-pro-stable/google-earth-pro-stable_${version}-r0_${arch}.deb";
    sha256 = "sha256-ynVnHveF5hPQwkvu+RRCnAR+rEhkG3x5+8EbQv77C3o=";
  };

  nativeBuildInputs = [
    dpkg
    makeWrapper
    autoPatchelfHook
    libsForQt5.wrapQtAppsHook
  ];
  propagatedBuildInputs = [ xkeyboard-config ];
  buildInputs = [
    dbus
    cups
    fontconfig
    freetype
    glib
    gst_all_1.gst-plugins-base
    gst_all_1.gstreamer
    libGL
    libGLU
    libsm
    libx11
    libxcomposite
    libxi
    libxrender
    libproxy
    libxcb
    libxml2_13
    sqlite
    zlib
    alsa-lib
  ];

  doInstallCheck = true;

  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack

    # deb file contains a setuid binary, so 'dpkg -x' doesn't work here
    mkdir deb
    dpkg --fsys-tarfile $src | tar --extract -C deb

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir $out
    mv deb/usr/* $out/
    rmdir deb/usr
    mv deb/* $out/
    rm $out/bin/google-earth-pro $out/opt/google/earth/pro/googleearth

    # patch and link googleearth binary
    ln -s $out/opt/google/earth/pro/googleearth-bin $out/bin/googleearth-pro

    # patch and link gpsbabel binary
    ln -s $out/opt/google/earth/pro/gpsbabel $out/bin/gpsbabel

    # Add desktop config file and icons
    mkdir -p $out/share/{applications,icons/hicolor/{16x16,22x22,24x24,32x32,48x48,64x64,128x128,256x256}/apps,pixmaps}
    ln -s $out/opt/google/earth/pro/google-earth-pro.desktop $out/share/applications/google-earth-pro.desktop
    substituteInPlace $out/opt/google/earth/pro/google-earth-pro.desktop \
      --replace-fail "Exec=/opt/google/earth/pro/google-earth-pro %f" "Exec=$out/bin/googleearth-pro" \
      --replace-fail "MultipleArgs=false"$'\n' "" \
      --replace-fail "Name=Google Earth" "Name=Google Earth Pro" \
      --replace-fail "Categories=Application;Network" "Categories=Education;Geography;" \
      --replace-fail "Comment=Explore, search and discover the planet" \
        "Comment=Explore, search and discover the planet
    Keywords=google;earth;pro;globe;maps;map;satellite;planet;"
    for size in 16 22 24 32 48 64 128 256; do
      ln -s $out/opt/google/earth/pro/product_logo_"$size".png $out/share/icons/hicolor/"$size"x"$size"/apps/google-earth-pro.png
    done
    ln -s $out/opt/google/earth/pro/product_logo_256.png $out/share/pixmaps/google-earth-pro.png

    runHook postInstall
  '';

  installCheckPhase = ''
    $out/bin/gpsbabel -V > /dev/null
  '';

  # wayland is not supported by Qt included in binary package, so make sure it uses xcb
  postFixup = ''
    wrapProgram $out/bin/googleearth-pro \
      --set QT_QPA_PLATFORM xcb \
      --set QT_XKB_CONFIG_ROOT "${xkeyboard-config}/share/X11/xkb"
  '';

  meta = {
    description = "World sphere viewer";
    homepage = "https://www.google.com/earth/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      xddxdd
    ];
    platforms = lib.platforms.linux;
    knownVulnerabilities = [
      "Includes vulnerable versions of bundled libraries: openssl, ffmpeg, gdal, and proj."
    ];
  };
}
