{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-image-reaction";
  version = "1.4.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "scaledteam";
    repo = "obs-image-reaction";
    tag = finalAttrs.version;
    hash = "sha256-LSocQZXNN9xujwlD4/WQ474mjaXbIcxwURYEB7vPIUI=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin providing an image source that reacts to a sound source";
    homepage = "https://github.com/scaledteam/obs-image-reaction";
    changelog = "https://github.com/scaledteam/obs-image-reaction/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
