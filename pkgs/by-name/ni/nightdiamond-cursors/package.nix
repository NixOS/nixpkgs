{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "nightdiamond-cursors";
  version = "0-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "vimlinuz";
    repo = "NightDiamond-cursors";
    rev = "1ae71acaf30e7352885e3997ec6b63e3addef549";
    hash = "sha256-mUUV7QbN2tOYZqQzbQR68+vGHdfVkvYPetEgRUPERpE=";
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons
    cp -r NightDiamond-* $out/share/icons/
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/vimlinuz/NightDiamond-cursors";
    description = "NightDiamond cursor themes";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ vimlinuz ];
  };
}
