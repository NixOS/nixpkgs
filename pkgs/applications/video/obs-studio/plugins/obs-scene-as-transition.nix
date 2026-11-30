{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation rec {
  pname = "obs-scene-as-transition";
  version = "1.3.1";

  src = fetchFromGitHub {
    owner = "StreamUPTips";
    repo = "obs-streamup-scene-as-transition";
    tag = version;
    hash = "sha256-98ny0ohfpJHAvXUoHcGGBKtmuO/n7NTwO0hbnSFjDn0=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  postInstall = ''
    rm -rf $out/obs-plugins $out/data
  '';

  meta = {
    description = "OBS Studio plugin that will allow you to use a Scene as a transition";
    homepage = "https://github.com/StreamUPTips/obs-streamup-scene-as-transition";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
}
