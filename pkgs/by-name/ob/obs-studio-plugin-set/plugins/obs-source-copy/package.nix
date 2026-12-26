{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-source-copy";
  version = "0.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-source-copy";
    tag = finalAttrs.version;
    hash = "sha256-3yCOQOMG41qH8W86xcnztEir4lx0MC2XYXOQ2EXcBHU=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to copy and paste scenes, sources and filters";
    homepage = "https://github.com/exeldro/obs-source-copy";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
