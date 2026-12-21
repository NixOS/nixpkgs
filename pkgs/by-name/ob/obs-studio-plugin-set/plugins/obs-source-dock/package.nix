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
  pname = "obs-source-dock";
  version = "0.5.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-source-dock";
    tag = finalAttrs.version;
    hash = "sha256-nLoisn6m4/n/pSP32iMMXm2FA1JIIP0xJnqK/vPv08k=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to show sources in docks";
    homepage = "https://github.com/exeldro/obs-source-dock";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
