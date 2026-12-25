{
  lib,
  stdenv,
  udevCheckHook,
}:

stdenv.mkDerivation rec {
  pname = "numworks-udev-rules";
  version = "0-unstable-2026-12-06";

  # Updated rules can be found here (requires logging in):
  # https://my.numworks.com/devices/upgrade
  udevRules = ./50-numworks-calculator.rules;
  dontUnpack = true;

  nativeBuildInputs = [
    udevCheckHook
  ];

  doInstallCheck = true;

  installPhase = ''
    install -Dm 644 "${udevRules}" "$out/lib/udev/rules.d/50-numworks-calculator.rules"
  '';

  meta = {
    description = "Udev rules for Numworks calculators";
    homepage = "https://numworks.com";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}
