{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  efl,
  directoryListingUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "evisum";
  version = "2.0.21";

  src = fetchurl {
    url = "https://download.enlightenment.org/rel/apps/evisum/evisum-${finalAttrs.version}.tar.xz";
    hash = "sha256-Z4N/Ui/P68LT5rO0bEHM2qWGx54nvZxEqjoc4cGGm8U=";
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    efl
  ];

  passthru.updateScript = directoryListingUpdater { };

  meta = {
    description = "System and process monitor written with EFL";
    mainProgram = "evisum";
    homepage = "https://git.enlightenment.org/enlightenment/evisum";
    license = lib.licenses.isc;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.enlightenment ];
  };
})
