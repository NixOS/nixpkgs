{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-stroke-glow-shadow";
  version = "1.6.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "FiniteSingularity";
    repo = "obs-stroke-glow-shadow";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h0AYCN0BhOi2jtmFXAMdarl/D55I4sR/mlVip9NgeJ4=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS plugin to provide efficient Stroke, Glow, and Shadow effects on masked sources";
    homepage = "https://github.com/FiniteSingularity/obs-stroke-glow-shadow";
    changelog = "https://github.com/FiniteSingularity/obs-stroke-glow-shadow/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
