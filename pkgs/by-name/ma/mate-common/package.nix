{
  lib,
  stdenvNoCC,
  fetchurl,
  bashNonInteractive,
  gitUpdater,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "mate-common";
  version = "1.28.0";

  src = fetchurl {
    url = "https://pub.mate-desktop.org/releases/${lib.versions.majorMinor finalAttrs.version}/mate-common-${finalAttrs.version}.tar.xz";
    sha256 = "QrfCzuJo9x1+HBrU9pvNoOzWVXipZyIYfGt2N40mugo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebangs of mate-autogen and mate-doc-common
  buildInputs = [ bashNonInteractive ];

  enableParallelBuilding = true;

  passthru.updateScript = gitUpdater {
    url = "https://github.com/mate-desktop/mate-common";
    odd-unstable = true;
    rev-prefix = "v";
  };

  meta = {
    description = "Common files for development of MATE packages";
    homepage = "https://mate-desktop.org";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    teams = [ lib.teams.mate ];
  };
})
