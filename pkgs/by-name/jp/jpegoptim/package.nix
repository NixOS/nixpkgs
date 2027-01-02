{
  lib,
  stdenv,
  fetchFromGitHub,
  libjpeg,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.5.7";
  pname = "jpegoptim";

  src = fetchFromGitHub {
    owner = "tjko";
    repo = "jpegoptim";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-ahu2zuLkzhDZn4H9u6ySIfK09DrvQxUY0nFtoZjlcrc=";
  };

  # There are no checks, it seems.
  doCheck = false;

  buildInputs = [ libjpeg ];

  meta = {
    description = "Optimize JPEG files";
    homepage = "https://www.kokkonen.net/tjko/projects.html";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    platforms = lib.platforms.all;
    mainProgram = "jpegoptim";
  };
})
