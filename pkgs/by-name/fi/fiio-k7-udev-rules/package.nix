{
  lib,
  stdenvNoCC,
  udevCheckHook,
  writeTextFile,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fiio-k7-udev-rules";
  version = "0-unstable-2026-12-10";

  nativeBuildInputs = [ udevCheckHook ];
  src = writeTextFile {
    name = "69-fiio-k7.rules";
    text = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTRS{idVendor}=="2972", ATTRS{idProduct}=="0047", TEST=="power/control", ATTR{power/control}="on"
    '';
  };

  dontConfigure = true;
  dontUnpack = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/lib/udev/rules.d/69-fiio-k7.rules
    runHook postInstall
  '';

  meta = {
    description = "Fiio K7 Dac Udev Rules, To fix power cycle spam during boot and during normal computer runtime.";
    longDescription = ''
      Fiio K7 Dac Udev Rules. These fix power cycling on the DAC's port.
      Without the rules, the systemd-journal is constantly spammed with attempts from Linux to power-cycle the externally powered device.
    '';
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ kruziikrel13 ];
  };
})
