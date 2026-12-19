{
  lib,
  python3Packages,
  proxmark3,
}:

python3Packages.buildPythonApplication {
  pname = "pm5-ble-bridge";
  # The bridge ships with the Proxmark3 client and follows its releases.
  inherit (proxmark3) version src;
  pyproject = false;

  dependencies = [ python3Packages.bleak ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 client/pm5_ble_bridge.py $out/bin/pm5-ble-bridge
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/pm5-ble-bridge --help > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Bridge the BLE link of a Proxmark5 battery/wireless module to a TCP port or PTY for the Proxmark3 client";
    homepage = "https://github.com/RfidResearchGroup/proxmark3/blob/master/doc/md/PM5_Start_Here/PM5-BWM-USAGE.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ tioan ];
    mainProgram = "pm5-ble-bridge";
    platforms = lib.platforms.unix;
  };
}
