{
  lib,
  stdenv,
  fetchurl,
  asar,
  autoPatchelfHook,
  dpkg,
  electron_44,
  makeWrapper,
}:

let
  pname = "paper-desktop";
  sources = import ./sources.nix { inherit fetchurl; };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "paper-desktop: unsupported system: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  inherit pname;
  inherit (source) version src;

  nativeBuildInputs = [
    asar
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  dontConfigure = true;
  dontBuild = true;

  __structuredAttrs = true;
  strictDeps = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --extract $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt/Paper $out/bin $out/share/applications $out/share/icons
    cp -r opt/Paper/resources $out/opt/Paper/resources
    chmod -R u+w $out/opt/Paper/resources

    # process.resourcesPath points to the nixpkgs Electron resources directory,
    # so point it at the application's resources instead.
    asar extract $out/opt/Paper/resources/app.asar $TMPDIR/app
    find $TMPDIR/app -type f \( -name '*.js' -o -name '*.cjs' -o -name '*.mjs' \) -exec \
      sed -i 's|process\.resourcesPath|"$out/opt/Paper/resources"|g' {} +

    # Updates cannot be applied to the read-only Nix store.
    substituteInPlace $TMPDIR/app/node_modules/electron-updater/out/AppUpdater.js \
      --replace-fail 'async isUpdateAvailable(updateInfo) {' 'async isUpdateAvailable(updateInfo) { return false;'

    rm -rf $out/opt/Paper/resources/app.asar.unpacked
    asar pack \
      --unpack='**/{dist/cli-bin/**,node_modules/@typescript/typescript-linux-x64/**}' \
      $TMPDIR/app $out/opt/Paper/resources/app.asar

    cp -r usr/share/icons/hicolor $out/share/icons/
    install -Dm644 usr/share/applications/paper-desktop.desktop \
      $out/share/applications/paper-desktop.desktop
    sed -i 's|^Exec=.*|Exec=paper-desktop %U|' \
      $out/share/applications/paper-desktop.desktop

    makeWrapper ${lib.getExe electron_44} $out/bin/paper-desktop \
      --add-flags "$out/opt/Paper/resources/app.asar" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --set-default ELECTRON_IS_DEV 0 \
      --inherit-argv0

    runHook postInstall
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Native desktop client for the Paper collaborative design tool";
    homepage = "https://paper.design";
    changelog = "https://paper.design/build-log";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "paper-desktop";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
