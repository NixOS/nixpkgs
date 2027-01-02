{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  imlib2,
  libx11,
  libxinerama,
  libxrandr,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hsetroot";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "himdel";
    repo = "hsetroot";
    rev = finalAttrs.version;
    hash = "sha256-+afEdhj5bVcDGeqNyOMema0wvpFvp+L5tlGRcZveFgY=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    imlib2
    libx11
    libxinerama
    libxrandr
  ];

  makeFlags = [ "PREFIX=$(out)" ];

  preInstall = ''
    mkdir -p "$out/bin"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Allows you to compose wallpapers ('root pixmaps') for X";
    homepage = "https://github.com/himdel/hsetroot";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "hsetroot";
    platforms = lib.platforms.unix;
  };
})
