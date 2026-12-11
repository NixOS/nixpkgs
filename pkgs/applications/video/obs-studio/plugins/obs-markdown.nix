{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
}:

stdenv.mkDerivation rec {
  pname = "obs-markdown";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-markdown";
    rev = version;
    hash = "sha256-AUDpwFRYRvL2As0cczUiQIjPeTi9yPczjh9AEkSFd2o=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  postInstall = ''
    rm -rf $out/obs-plugins $out/data
  '';

  dontWrapQtApps = true;

  meta = {
    description = "Plugin for OBS Studio to add Markdown sources";
    homepage = "https://github.com/exeldro/obs-markdown";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
}
