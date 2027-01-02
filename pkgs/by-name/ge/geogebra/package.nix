{
  lib,
  stdenv,
  fetchurl,
  libGL,
  libxxf86vm,
  jre,
  makeDesktopItem,
  makeWrapper,
  unzip,
  language ? "en_US",
}:
let
  pname = "geogebra";
  version = "5-4-938-0";

  srcIcon = fetchurl {
    url = "https://web.archive.org/web/20200227000442if_/https://static.geogebra.org/images/geogebra-logo.svg";
    hash = "sha256-Vd7Wteya04JJT4WNirXe8O1sfVKUgc0hKGOy7d47Xgc=";
  };

  desktopItem = makeDesktopItem {
    name = "geogebra";
    exec = "geogebra";
    icon = "geogebra";
    desktopName = "Geogebra";
    genericName = "Geogebra";
    comment = meta.description;
    categories = [
      "Education"
      "Science"
      "Math"
    ];
    mimeTypes = [
      "application/vnd.geogebra.file"
      "application/vnd.geogebra.tool"
    ];
  };

  mimePackage = ./mimetypes.xml;

  meta = {
    description = "Dynamic mathematics software with graphics, algebra and spreadsheets";
    longDescription = ''
      Dynamic mathematics software for all levels of education that brings
      together geometry, algebra, spreadsheets, graphing, statistics and
      calculus in one easy-to-use package.
    '';
    homepage = "https://www.geogebra.org/";
    maintainers = with lib.maintainers; [
      sikmir
      soupglasses
    ];
    license = with lib.licenses; [
      gpl3
      cc-by-nc-sa-30
      geogebra
    ];
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode # some jars include native binaries
    ];
    platforms = with lib.platforms; linux ++ darwin;
    hydraPlatforms = [ ];
  };

  linuxPkg = stdenv.mkDerivation {
    inherit
      pname
      version
      meta
      srcIcon
      desktopItem
      mimePackage
      ;

    preferLocalBuild = true;

    src = fetchurl {
      urls = [
        "https://download.geogebra.org/installers/5.4/GeoGebra-Linux-Portable-${version}.tar.bz2"
        "https://web.archive.org/web/20261207235741/https://download.geogebra.org/installers/5.4/GeoGebra-Linux-Portable-${version}.tar.bz2"
      ];
      hash = "sha256-nwqIs41anLIDMpYnORySIijZLWiadbzXmWb7um7Qy2I=";
    };

    nativeBuildInputs = [ makeWrapper ];

    installPhase = ''
      install -D geogebra/* -t "$out/libexec/geogebra/"

      # The bundled jogl (required for 3D graphics) links to libxxf86vm, and loads libGL at runtime
      # OpenGL versions newer than 3.0 cause "javax.media.opengl.GLException: Not a GL2 implementation"
      makeWrapper "$out/libexec/geogebra/geogebra" "$out/bin/geogebra" \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [
            libGL
            libxxf86vm
          ]
        }" \
        --set MESA_GL_VERSION_OVERRIDE 3.0 \
        --set JAVACMD "${jre}/bin/java" \
        --set GG_PATH "$out/libexec/geogebra" \
        --add-flags "--language=${language}"

      install -Dm644 "${desktopItem}/share/applications/"* \
        -t $out/share/applications/

      install -Dm644 "${srcIcon}" \
        "$out/share/icons/hicolor/scalable/apps/geogebra.svg"

      install -Dm644 "${mimePackage}" \
        "$out/share/mime/packages/geogebra.xml"
    '';
  };

  darwinPkg = stdenv.mkDerivation {
    inherit pname version meta;

    preferLocalBuild = true;

    src = fetchurl {
      urls = [
        "https://download.geogebra.org/installers/5.4/GeoGebra-MacOS-Installer-withJava-${version}.zip"
        "https://web.archive.org/web/20261207235932/https://download.geogebra.org/installers/5.4/GeoGebra-MacOS-Installer-withJava-${version}.zip"
      ];
      hash = "sha256-6y/9edpgVnSW8XBnyVQoAeBKQnsR1J0vltGBXy2dD1w=";
    };

    dontUnpack = true;

    nativeBuildInputs = [ unzip ];

    installPhase = ''
      install -dm755 $out/Applications
      unzip $src -d $out/Applications
    '';
  };
in
if stdenv.hostPlatform.isDarwin then darwinPkg else linuxPkg
