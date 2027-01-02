{
  stdenv,
  lib,
  fetchFromGitHub,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "eventstat";
  version = "0.06.01";

  src = fetchFromGitHub {
    owner = "ColinIanKing";
    repo = "eventstat";
    rev = "V${finalAttrs.version}";
    hash = "sha256-BiXWn6C8nrZr5fxZJSjt2GUoPZ7mVg2GGXz+6SJ1hm8=";
  };

  buildInputs = [ ncurses ];
  installFlags = [
    "BINDIR=${placeholder "out"}/bin"
    "MANDIR=${placeholder "out"}/share/man/man8"
    "BASHDIR=${placeholder "out"}/share/bash-completion/completions"
  ];

  meta = {
    description = "Simple monitoring of system events";
    mainProgram = "eventstat";
    homepage = "https://github.com/ColinIanKing/eventstat";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
