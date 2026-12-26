{
  lib,
  stdenv,
  buildNpmPackage,
  makeDesktopItem,
  copyDesktopItems,

  electron_44,
  zip,
  makeWrapper,
  darwin,

  gomuks-web,
}:
let
  electron = electron_44;
in
buildNpmPackage (finalAttrs: {
  pname = "gomuks-desktop";

  __structuredAttrs = true;

  inherit (gomuks-web) version src;
  sourceRoot = "${finalAttrs.src.name}/desktop";

  npmBuildScript = "package";

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-mHqP2nJOWkN2kkSyKxcS/b/EJQR0F3Gv/qfky3vuWMM=";

  patches = [
    # allow specifying location of icons and gomuks-web binary at runtime
    ./resources-path.patch

    # prevent electron forge from signing the app itself
    ./electron-forge-disable-signing.patch

    # make build reproducible by fixing the build time in the binary
    ./build-timestamp.patch
  ];

  nativeBuildInputs = [
    zip
    makeWrapper
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    # electron-forge's console output is squeezed into one narrow column if unset
    CI = "1";
  };

  postConfigure = ''
    # electron files need to be writable on Darwin
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    pushd electron-dist
    zip -0Xqr ../electron.zip .
    popd

    rm -r electron-dist

    # force @electron/packager to use our electron instead of downloading it, even if it is a different version
    substituteInPlace node_modules/@electron/packager/dist/packager.js \
        --replace-fail 'await this.getElectronZipPath(downloadOpts)' '"electron.zip"'
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mkdir -p $out/share/gomuks-desktop
    cp -r out/gomuks-desktop-*/resources $out/share/gomuks-desktop

    mkdir -p $out/share/icons/hicolor/512x512/apps
    cp $src/desktop/icon.png $out/share/icons/hicolor/512x512/apps/gomuks-desktop.png

    makeWrapper ${lib.getExe electron} $out/bin/gomuks-desktop \
      --add-flags $out/share/gomuks-desktop/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --set-default GOMUKS_DESKTOP_BINARY_PATH ${gomuks-web}/bin/gomuks-web \
      --set-default GOMUKS_DESKTOP_RESOURCES_PATH $out/share/gomuks-desktop/resources/ \
      --inherit-argv0

    runHook copyDesktopItems
    runHook postInstall
  ''
  + lib.optionalString (stdenv.hostPlatform.isDarwin) ''
    mkdir -p $out/Applications

    cp -r out/gomuks-desktop-*/gomuks-desktop.app $out/Applications/
    mv $out/Applications/{gomuks-desktop,Gomuks}.app

    mv $out/Applications/Gomuks.app/Contents/MacOS/gomuks-desktop \
      $out/Applications/Gomuks.app/Contents/MacOS/gomuks-desktop-bin
    makeWrapper $out/Applications/Gomuks.app/Contents/MacOS/gomuks-desktop-bin \
      $out/Applications/Gomuks.app/Contents/MacOS/gomuks-desktop \
      --set-default GOMUKS_DESKTOP_BINARY_PATH ${gomuks-web}/bin/gomuks-web \
      --set-default GOMUKS_DESKTOP_RESOURCES_PATH $out/Applications/Gomuks.app/Contents/Resources/ \
      --inherit-argv0

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "gomuks-desktop";
      comment = "Matrix client written in Go (Electron frontend)";
      genericName = "Matrix Client";
      desktopName = "Gomuks";
      exec = "gomuks-desktop %u";
      terminal = false;
      type = "Application";
      icon = "gomuks-desktop";
      categories = [
        "Network"
        "InstantMessaging"
        "Chat"
      ];
      mimeTypes = [ "x-scheme-handler/matrix" ];
    })
  ];

  meta = {
    homepage = "https://maunium.net/go/gomuks/";
    description = "${gomuks-web.meta.description} (Electron frontend)";
    mainProgram = "gomuks-desktop";
    inherit (gomuks-web.meta) license;
    maintainers = with lib.maintainers; [
      logn
      xaltsc
    ];
    platforms = electron.meta.platforms;
  };
})
