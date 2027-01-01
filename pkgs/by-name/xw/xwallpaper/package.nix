{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  installShellFiles,
  pixman,
  libxcb-util,
  libxcb-image,
  libseccomp,
  libjpeg,
  libpng,
  libxpm,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xwallpaper";
  version = "0.7.7";

  src = fetchFromGitHub {
    owner = "stoeckmann";
    repo = "xwallpaper";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-rTSLgJ2tu8p+POa3wsU+qnA2kBk2oGGkfZCtJArxLLw=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    installShellFiles
  ];
  buildInputs = [
    pixman
    libxcb-image
    libxcb-util
    libseccomp
    libjpeg
    libpng
    libxpm
  ];

  postInstall = ''
    installShellCompletion --zsh _xwallpaper
  '';

  meta = {
    homepage = "https://github.com/stoeckmann/xwallpaper";
    description = "Utility for setting wallpapers in X";
    license = lib.licenses.isc;
    maintainers = [ ];
    platforms = lib.platforms.linux;
    mainProgram = "xwallpaper";
  };
})
