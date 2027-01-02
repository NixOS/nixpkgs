{
  stdenv,
  lib,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "power-calibrate";
  version = "0.01.38";

  src = fetchFromGitHub {
    owner = "ColinIanKing";
    repo = "power-calibrate";
    rev = "V${finalAttrs.version}";
    hash = "sha256-yULT75Daz6uXj7yJtvIoPBRhSHtAbFRmC2Xmw6Q9Zos=";
  };

  installFlags = [
    "BINDIR=${placeholder "out"}/bin"
    "MANDIR=${placeholder "out"}/share/man/man8"
    "BASHDIR=${placeholder "out"}/share/bash-completion/completions"
  ];

  meta = {
    description = "Tool to calibrate power consumption";
    mainProgram = "power-calibrate";
    homepage = "https://github.com/ColinIanKing/power-calibrate";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
