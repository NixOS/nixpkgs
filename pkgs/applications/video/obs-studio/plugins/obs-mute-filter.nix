{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation rec {
  pname = "obs-mute-filter";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "norihiro";
    repo = "obs-mute-filter";
    rev = version;
    hash = "sha256-js6WNKHJeSRmaysM2sOquY3XhbbXxuD1fG3zVEL0j6E=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  meta = {
    description = "OBS Studio plugin to mute audio of a source";
    homepage = "https://github.com/norihiro/obs-mute-filter";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
}
