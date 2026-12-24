{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libarchive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "genext2fs";
  version = "1.7.3";

  src = fetchFromGitHub {
    owner = "bestouff";
    repo = "genext2fs";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-nQ9euSQMf1E7V7E34R2zu65/re//2YOPYPxSXHoFmAE=";
  };

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [
    libarchive
  ];

  configureFlags = [
    "--enable-libarchive"
  ];

  doCheck = true;
  checkPhase = ''
    ./test.sh
  '';

  meta = {
    homepage = "https://github.com/bestouff/genext2fs";
    description = "Tool to generate ext2 filesystem images without requiring root privileges";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.bjornfor ];
    mainProgram = "genext2fs";
  };
})
