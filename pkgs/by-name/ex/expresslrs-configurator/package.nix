{
  lib,
  stdenv,
  fetchzip,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  electron,
  asar,
  git,
  python3,
}:

let
  pname = "expresslrs-configurator";
  version = "1.8.5";
  installPath = "share/${pname}";
  resourcesPath = "${installPath}/resources";
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchzip {
    url = "https://github.com/ExpressLRS/ExpressLRS-Configurator/releases/download/v${version}/${pname}-${version}.zip";
    stripRoot = false;
    hash = "sha256-Eqg0kUBoedG04npLkWPkQFRIp07bNSowOvanG+DT/8w=";
  };

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
    asar
  ];

  desktopItems = [
    (makeDesktopItem {
      name = pname;
      exec = pname;
      icon = pname;
      desktopName = "ExpressLRS Configurator";
      comment = "Configuration tool for ExpressLRS";
      categories = [
        "Utility"
        "Development"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/${installPath} $out/bin $out/share/icons/hicolor/512x512/apps
    cp -r $src/locales $src/resources $out/${installPath}/
    chmod -R u+w $out/${resourcesPath}

    # patch asar absolute paths
    asar extract $out/${resourcesPath}/app.asar $TMPDIR/app
    substituteInPlace $TMPDIR/app/dist/main/main.js \
      --replace-fail 'process.resourcesPath' "'$out/${resourcesPath}'" \
      --replace-fail '__dirname,"../../devices"' "'$out/${resourcesPath}/devices'" \
      --replace-fail '__dirname,"../../assets"' "'$out/${resourcesPath}/assets'" \
      --replace-fail '__dirname,"../../dependencies"' "'$out/${resourcesPath}/dependencies'" \
      --replace-fail '__dirname,"../","i18n","locales"' "'$out/${resourcesPath}/i18n/locales'" \
      --replace-fail '__dirname,"../../.erb/dll/preload.js"' '__dirname,"preload.js"'
    asar pack $TMPDIR/app $out/${resourcesPath}/app.asar

    makeWrapper '${lib.getExe electron}' "$out/bin/${pname}" \
      --add-flags "$out/${resourcesPath}/app.asar" \
      --prefix PATH : ${
        lib.makeBinPath [
          git
          python3
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ (lib.getLib stdenv.cc.cc) ]} \
      --set ELECTRON_OVERRIDE_DIST_PATH "${electron}/lib/electron" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}"

    runHook postInstall
  '';

  meta = {
    description = "Cross-platform build & configuration tool for ExpressLRS";
    homepage = "https://github.com/ExpressLRS/ExpressLRS-Configurator";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ asamonik ];
    mainProgram = "expresslrs-configurator";
  };
}
