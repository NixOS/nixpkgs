{
  autoPatchelfHook,
  copyDesktopItems,
  fetchurl,
  glib,
  glib-networking,
  gtk3,
  jdk21_headless,
  jre_minimal,
  lib,
  libsecret,
  makeDesktopItem,
  stdenvNoCC,
  webkitgtk_4_1,
  wrapGAppsHook3,
  imagemagick,
  gitUpdater,
}:
let
  jre = jre_minimal.override {
    jdk = jdk21_headless;
    modules = [
      "java.base"
      "java.desktop"
      "jdk.localedata"
      "java.management"
      "java.naming"
      "java.net.http"
      "java.security.jgss"
      "java.sql"
      "java.xml"
      "jdk.crypto.ec"
      "jdk.net"
      "jdk.httpserver"
      "jdk.unsupported"
      "jdk.xml.dom"
    ];
  };

  runtimeLibs = [
    glib
    gtk3
    libsecret
    webkitgtk_4_1
  ];

  arch = stdenvNoCC.hostPlatform.parsed.cpu.name;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "PortfolioPerformance";
  version = "0.91.0";

  src = fetchurl {
    url = "https://github.com/buchen/portfolio/releases/download/${finalAttrs.version}/PortfolioPerformance-${finalAttrs.version}-linux.gtk.${arch}.tar.gz";
    hash = "sha256-Oz12ufcMYpu0txKKW8VVJUeKSq1xu3hqiIdVLwNTe+M=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    imagemagick
    wrapGAppsHook3
  ];

  buildInputs = runtimeLibs ++ [ glib-networking ];

  dontWrapGApps = true;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/portfolio
    cp -av ./* $out/portfolio

    # Remove JNA's native libraries for other platforms
    find $out/portfolio/plugins/com.sun.jna_*/com/sun/jna -mindepth 1 -maxdepth 1 \
      -type d -name '*-*' ! -name linux-${lib.replaceString "_" "-" arch} -exec rm -r {} +
    rm -r $out/portfolio/plugins/com.sun.jna_*/com/sun/jna/win32

    # Eclipse source bundles are not needed at runtime.
    rm -f $out/portfolio/plugins/*.source_*.jar
    rm -rf $out/portfolio/configuration/org.eclipse.equinox.source

    mkdir -p $out/share/icons/hicolor/256x256/apps
    magick $out/portfolio/icon.xpm $out/share/icons/hicolor/256x256/apps/portfolio.png

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper $out/portfolio/PortfolioPerformance $out/bin/portfolio \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --prefix PATH : ${lib.makeBinPath [ jre ]}
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "Portfolio";
      exec = "portfolio";
      icon = "portfolio";
      comment = "Calculate Investment Portfolio Performance";
      desktopName = "Portfolio Performance";
      categories = [ "Office" ];
      startupWMClass = "Portfolio Performance";
    })
  ];

  passthru.updateScript = gitUpdater { url = "https://github.com/buchen/portfolio.git"; };

  meta = {
    description = "Simple tool to calculate the overall performance of an investment portfolio";
    homepage = "https://www.portfolio-performance.info/";
    changelog = "https://github.com/buchen/portfolio/releases/tag/${finalAttrs.version}";
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    license = lib.licenses.epl10;
    maintainers = with lib.maintainers; [
      kilianar
      oyren
      shawn8901
    ];
    mainProgram = "portfolio";
    platforms = [ "x86_64-linux" ];
  };
})
