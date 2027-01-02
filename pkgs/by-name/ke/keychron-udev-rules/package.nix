{
  lib,
  stdenvNoCC,
  udevCheckHook,
  writeTextFile,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "keychron-udev-rules";
  version = "0-unstable-2026-12-26";

  nativeBuildInputs = [ udevCheckHook ];

  src = writeTextFile {
    name = "69-keychron.rules";
    text = ''
      # Configuration interfaces that qmk-udev-rules does not recognize.
      # When adding a device, match only that interface, because others can carry key presses.

      # Interface 4:
      # - d028: Ultra-Link 8K, wireless receiver shared by mice and keyboards
      # - d048: M5 8K, mouse connected by cable
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ENV{ID_VENDOR_ID}=="3434", ENV{ID_MODEL_ID}=="d028|d048", ENV{ID_USB_INTERFACE_NUM}=="04", TAG+="uaccess"

      # Stop Linux from treating Keychron keyboards as joysticks.
      # Remove once systemd includes https://github.com/systemd/systemd/pull/45637
      KERNEL=="event*", SUBSYSTEM=="input", ENV{ID_VENDOR_ID}=="3434", ENV{ID_INPUT_JOYSTICK}=="*?", ENV{ID_INPUT_JOYSTICK}=""
    '';
  };

  dontConfigure = true;
  dontUnpack = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 $src $out/lib/udev/rules.d/69-keychron.rules
    runHook postInstall
  '';

  doInstallCheck = true;

  meta = {
    description = "Keychron Keyboard Udev Rules, fixes issues with keyboard detection on Linux & permissions on Keychron Launcher";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ kruziikrel13 ];
  };
})
