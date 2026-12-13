{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  openexr,
  libtiff,
  aces-container,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ctl";
  version = "1.5.5";

  src = fetchFromGitHub {
    owner = "aces-aswf";
    repo = "CTL";
    rev = "ctl-${finalAttrs.version}";
    hash = "sha256-X6W6IXZUMBTZJTzpAk7FmoEhSPELTmhYv68dZmqUJ2g=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    openexr
    libtiff
    aces-container
  ];

  meta = {
    description = "Programming language for digital color management";
    homepage = "https://github.com/aces-aswf/CTL";
    changelog = "https://github.com/aces-aswf/CTL/blob/${finalAttrs.src.rev}/CHANGELOG";
    license = lib.licenses.ampas;
    maintainers = with lib.maintainers; [ paperdigits ];
    mainProgram = "ctl";
    platforms = lib.platforms.all;
  };
})
