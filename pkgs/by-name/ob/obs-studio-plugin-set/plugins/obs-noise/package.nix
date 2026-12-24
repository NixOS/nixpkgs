{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-noise";
  version = "1.1.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "FiniteSingularity";
    repo = "obs-noise";
    tag = "v${finalAttrs.version}";
    hash = "sha256-koU3xqGZ3gWBGd+EMDG/GkarSB9rZibFasprMSqVFg8=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plug-in for noise generation and noise effects for OBS";
    homepage = "https://github.com/FiniteSingularity/obs-noise";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
