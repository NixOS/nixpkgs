{
  stdenv,
  lib,
  fetchFromGitHub,
  json_c,
  libbsd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "health-check";
  version = "0.04.02";

  src = fetchFromGitHub {
    owner = "ColinIanKing";
    repo = "health-check";
    rev = "V${finalAttrs.version}";
    hash = "sha256-5T+TteQFgm24cGV36FCA3IvHK+8rh4AzdjRG9s5nD4Q=";
  };

  buildInputs = [
    json_c
    libbsd
  ];

  makeFlags = [
    "JSON_OUTPUT=y"
    "FNOTIFY=y"
  ];

  installFlags = [
    "BINDIR=${placeholder "out"}/bin"
    "MANDIR=${placeholder "out"}/share/man/man8"
    "BASHDIR=${placeholder "out"}/share/bash-completion/completions"
  ];

  meta = {
    description = "Process monitoring tool";
    mainProgram = "health-check";
    homepage = "https://github.com/ColinIanKing/health-check";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
