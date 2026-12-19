{
  alsa-lib,
  autoPatchelfHook,
  copyDesktopItems,
  fetchurl,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gtk3,
  imagemagick,
  lib,
  libsecret,
  libx11,
  libxtst,
  makeDesktopItem,
  makeWrapper,
  openjdk21,
  stdenvNoCC,
  webkitgtk_4_1,
  wrapGAppsHook3,
}:

let
  # the icon from updstream is wrong for linux, downloading the windows icon
  customIcon = fetchurl {
    url = "https://raw.githubusercontent.com/ModelioOpenSource/Modelio/d3c773fea6b00d14bee28913e980cbeb6f691da5/products/opensource/icons/modelio.ico";
    hash = "sha256-pd30jOhaV1CT+PGxVNbHGgkYJ5m498Ktnqd/l/RggC8=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "modelio";
  # Using .tgz package instead of building from source as the build process uses eclipse gui as a necessary build step.
  # Building from source steps: https://github.com/ModelioOpenSource/Modelio/wiki/Build-Modelio-Index
  # I was unsuccessful in the attempt to build it via cli.
  version = "6.2.0";

  src = fetchurl {
    url = "https://github.com/ModelioOpenSource/Modelio/releases/download/v${finalAttrs.version}/Modelio-Open-Source-${finalAttrs.version}_64_Linux.tgz";
    hash = "sha256-cOjHlwOUGkrkK6aZR4HmO7NHqpTgCAnQ+byrsndsqgQ=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    makeWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    glib
    glib-networking
    gsettings-desktop-schemas
    gtk3
    libsecret
    libx11
    libxtst
  ];

  strictDeps = true;
  __structuredAttrs = true;
  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  # upstream no doesn't provides a .desktop file
  desktopItems = [
    (makeDesktopItem {
      name = "modelio";
      comment = "An Integrated Model-Driven Development Environment (MDA)";
      exec = "modelio";
      icon = "modelio";
      terminal = false;
      categories = [
        "GTK"
        "Development"
        "IDE"
      ];
      keywords = [
        "UML"
        "Modeler"
      ];
      desktopName = "Modelio Open Source ${finalAttrs.version}";
    })
  ];

  installPhase = ''
    runHook preInstall

    rm -rf /jre

    mkdir -p $out/opt/modelio $out/bin
    cp -r * $out/opt/modelio

    # Remove upstream's blanket TLS error suppression
    substituteInPlace $out/opt/modelio/modelio.ini \
      --replace-fail "-Dorg.eclipse.swt.internal.webkitgtk.ignoretlserrors=true" ""

    mkdir -p $out/share/pixmaps
    # get the largest png saved in the .ico file
    magick "${customIcon}[$(magick identify -format '%p %[fx:w*h]\n' ${customIcon} | sort -k2 -nr | head -n1 | awk '{print $1}')]" \
       $out/share/pixmaps/modelio.png

    for size in 16 32 48 64 128 256; do
      mkdir -p $out/share/icons/hicolor/"$size"x"$size"/apps
      magick -background none $out/share/pixmaps/modelio.png -resize "$size"x"$size" $out/share/icons/hicolor/"$size"x"$size"/apps/modelio.png
    done

    runHook postInstall
  '';

  preFixup = ''
    makeWrapper $out/opt/modelio/modelio $out/bin/modelio \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${openjdk21}/bin" \
      --set JAVA_HOME "${openjdk21.home}" \
      --set WEBKIT_DISABLE_COMPOSITING_MODE "1" \
      --set WEBKIT_DISABLE_DMABUF_RENDERER "1" \
      --set GTK_THEME "Adwaita" \
      --set SWT_WEBKIT2 "1" \
      --set UBUNTU_MENUPROXY "0" \
      --set LIBOVERLAY_SCROLLBAR "0" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          gtk3
          glib
          webkitgtk_4_1
        ]
      }"
  '';

  meta = {
    homepage = "https://www.modelio.org/";
    changelog = "https://github.com/ModelioOpenSource/Modelio/releases/tag/v${finalAttrs.version}";
    description = "Open-source UML, BPMN, ArchiMate and SysML modeling environment";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ gamebeaker ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "modelio";
  };
})
