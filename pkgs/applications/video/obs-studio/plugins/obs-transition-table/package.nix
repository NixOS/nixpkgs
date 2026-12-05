{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  cmake,
  obs-studio,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-transition-table";
  version = "0.3.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-transition-table";
    tag = finalAttrs.version;
    hash = "sha256-xN74lvvnOUmOZR2BSfHfGOzhOTbUDdzbz5RKNgtLGx0=";
  };

  patches = [
    (fetchpatch2 {
      name = "qt-6.10-guiprivate.patch";
      url = "https://github.com/exeldro/obs-transition-table/commit/eb06df8e24ce9939cd9644ba2c3932d42cb42573.patch?full_index=1";
      hash = "sha256-ssWqKWB/p40ihNjWi3/pgspUSpFx9iQngSWyWEXLaA4=";
    })
  ];

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to add a Transition Table to the tools menu";
    homepage = "https://github.com/exeldro/obs-transition-table";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
