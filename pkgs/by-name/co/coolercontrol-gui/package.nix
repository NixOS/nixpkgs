# nixpkgs-update: no auto update
{
  lib,
  stdenv,
  cmake,
  coolercontrold,
  installShellFiles,
  nixosTests,
  qt6,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  inherit (coolercontrold) version src;

  pname = "coolercontrol";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    installShellFiles
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwebengine
  ];

  env.QT_QPA_PLATFORM = "offscreen";

  postInstall = ''
    install -Dm644 ../metadata/org.coolercontrol.CoolerControl.desktop -t $out/share/applications
    install -Dm644 ../metadata/org.coolercontrol.CoolerControl.metainfo.xml -t $out/share/metainfo
    install -Dm644 ../metadata/org.coolercontrol.CoolerControl{,-alert}.png -t $out/share/icons/hicolor/256x256/apps
    install -Dm644 ../metadata/org.coolercontrol.CoolerControl{,-alert}.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 ../metadata/org.coolercontrol.CoolerControl{,-alert}-symbolic.svg -t $out/share/icons/hicolor/symbolic/apps
    installManPage ../man/coolercontrol.1
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  sourceRoot = "${finalAttrs.src.name}/coolercontrol";

  versionCheckKeepEnvironment = [ "QT_QPA_PLATFORM" ];

  passthru.tests = { inherit (nixosTests) coolercontrol; };

  meta = {
    inherit (coolercontrold.meta)
      homepage
      changelog
      maintainers
      platforms
      ;
    description = "Desktop application for monitoring and controlling cooling devices";
    license = lib.licenses.gpl3Plus;
    mainProgram = "coolercontrol";
  };
})
