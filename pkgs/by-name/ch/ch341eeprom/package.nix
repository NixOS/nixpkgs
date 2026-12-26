{
  lib,
  stdenv,
  fetchFromGitHub,
  libusb1,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "ch341eeprom";
  version = "0-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "command-tab";
    repo = "ch341eeprom";
    rev = "d32916e1c5622c378d8985ef9a46426ca6119f13";
    hash = "sha256-zaUXTGBgD83ufSHoyhot/pvBJty1C8x4c9uCyJI3izs=";
  };

  buildInputs = [ libusb1 ];

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}cc" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 -T ch341eeprom $out/bin/ch341eeprom
    runHook postInstall
  '';

  passthru = {
    updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };
  };

  meta = {
    description = "Libusb based programming tool for 24Cxx serial EEPROMs using the WinChipHead CH341A IC";
    homepage = "https://github.com/command-tab/ch341eeprom";
    license = lib.licenses.gpl3Plus;
    mainProgram = "ch341eeprom";
    maintainers = with lib.maintainers; [ xokdvium ];
    platforms = with lib.platforms; darwin ++ linux;
  };
}
