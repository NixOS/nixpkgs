{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-scene-as-transition";
  version = "1.3.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "StreamUPTips";
    repo = "obs-streamup-scene-as-transition";
    tag = finalAttrs.version;
    hash = "sha256-98ny0ohfpJHAvXUoHcGGBKtmuO/n7NTwO0hbnSFjDn0=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  postInstall = ''
    rm -rf $out/obs-plugins $out/data
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin that will allow you to use a Scene as a transition";
    homepage = "https://github.com/StreamUPTips/obs-streamup-scene-as-transition";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
