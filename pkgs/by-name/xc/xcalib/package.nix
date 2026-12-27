{
  lib,
  stdenv,
  fetchFromCodeberg,
  cmake,
  ninja,
  libx11,
  libxxf86vm,
  libxrandr,
  samurai,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xcalib";
  version = "0.12";

  src = fetchFromCodeberg {
    owner = "OpenICC";
    repo = "xcalib";
    tag = finalAttrs.version;
    hash = "sha256-7b31BV+n9gBYOHR2Dzaocb3AUDvOlDp7brEM1d0IN8c=";
  };

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    libx11
    libxxf86vm
    libxrandr
    samurai
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    description = "Tiny monitor calibration loader for X and MS-Windows";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.linux;
    mainProgram = "xcalib";
  };
})
