{
  lib,
  stdenv,
  fetchFromGitHub,
  libusb1,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "ch341eeprom";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "command-tab";
    repo = "ch341eeprom";
    rev = "68246fc974fbcf37cf93d1709f4f150d107a00e2";
    hash = "sha256-cNCclPDSyySJHgZqZBXS4Jo6g2x/9y/VjQUKeIm/Uag=";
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
