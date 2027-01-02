{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  makeDesktopItem,
  copyDesktopItems,
  coreutils,
  dbus,
  gitMinimal,
  glib-networking,
  gtk3,
  libsoup_3,
  openssh,
  webkitgtk_4_1,
}:

let
  release = lib.importJSON ./release.json;
  systems = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
  };
  system =
    systems.${stdenv.hostPlatform.system}
      or (throw "tend has no build for ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "tend";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/brianjmeier/tend/releases/download/v${finalAttrs.version}/Tend-${finalAttrs.version}-${system}.tar.gz";
    hash = release.hashes.${system};
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    wrapGAppsHook3
  ];

  buildInputs = [
    dbus
    glib-networking
    gtk3
    libsoup_3
    stdenv.cc.cc.lib
    webkitgtk_4_1
  ];

  dontConfigure = true;
  dontBuild = true;
  # The daemon and its runtime carry their program after the ELF sections.
  dontStrip = true;
  # The window finds its files beside itself, so a wrapper runs it from there.
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib
    cp -r . $out/lib/tend
    chmod -R u=rwX,go=rX $out/lib/tend
    install -Dm644 share/tend/icon.png $out/share/icons/hicolor/512x512/apps/tend.png

    runHook postInstall
  '';

  preFixup = ''
    makeWrapper $out/lib/tend/bin/tend-window $out/bin/tend "''${gappsWrapperArgs[@]}" \
      --suffix PATH : ${
        lib.makeBinPath [
          coreutils
          gitMinimal
          openssh
        ]
      }
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "dev.tend";
      desktopName = "Tend";
      comment = "Gardens of agents";
      exec = "tend";
      icon = "tend";
      categories = [ "Development" ];
      startupWMClass = "tend-window";
    })
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    [[ "$($out/lib/tend/bin/tend-daemon --version)" == ${finalAttrs.version}+* ]]
    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Gardens of coding agents on your own computer";
    homepage = "https://tend.brianmeier.dev";
    changelog = "https://github.com/brianjmeier/tend/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames systems;
    maintainers = with lib.maintainers; [ brianjmeier ];
    mainProgram = "tend";
  };
})
