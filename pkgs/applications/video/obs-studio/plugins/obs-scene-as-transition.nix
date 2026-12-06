{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation rec {
  pname = "obs-scene-as-transition";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "andilippi";
    repo = "obs-scene-as-transition";
    rev = "v${version}";
    hash = "sha256-qeiJR68MqvhpzvY7yNnR6w77SvavlZTdbnGBWrd7iZM=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  # OBS's old plugin helpers give clang -stdlib=libc++ for C too, with -Werror.
  env = lib.optionalAttrs stdenv.cc.isClang {
    NIX_CFLAGS_COMPILE = "-Wno-error=unused-command-line-argument";
  };

  postInstall = ''
    rm -rf $out/obs-plugins $out/data
  '';

  meta = {
    description = "OBS Studio plugin that will allow you to use a Scene as a transition";
    homepage = "https://github.com/andilippi/obs-scene-as-transition";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
}
