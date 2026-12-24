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
  pname = "obs-downstream-keyer";
  version = "0.4.5";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-downstream-keyer";
    tag = finalAttrs.version;
    hash = "sha256-I/9j4tjo/Sy4qnWLAfsmwcSfFWygQ73ozMkCW05azZo=";
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to add a Downstream Keyer dock";
    homepage = "https://github.com/exeldro/obs-downstream-keyer";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
