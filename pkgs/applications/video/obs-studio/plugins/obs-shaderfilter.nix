{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
}:

stdenv.mkDerivation rec {
  pname = "obs-shaderfilter";
  version = "2.6.1";

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-shaderfilter";
    rev = version;
    hash = "sha256-wlilfhytjG5qQvdbOEE75T/jWr160KBwTGI8cZ06ihQ=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    (if stdenv.cc.isClang then "-Wno-error=unused-function" else "-Wno-error=discarded-qualifiers")
    "-Wno-error=deprecated-declarations"
  ];

  cmakeFlags = [
    "-DBUILD_OUT_OF_TREE=On"
  ];

  dontWrapQtApps = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    rm -rf $out/obs-plugins
    mv $out/data $out/share/obs
  '';

  meta = {
    description = "OBS Studio filter for applying an arbitrary shader to a source";
    homepage = "https://github.com/exeldro/obs-shaderfilter";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
}
