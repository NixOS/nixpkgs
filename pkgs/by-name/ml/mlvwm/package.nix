{
  lib,
  stdenv,
  fetchFromGitHub,
  gccmakedep,
  libx11,
  libxext,
  libxpm,
  imake,
  installShellFiles,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mlvwm";
  version = "0.9.4";

  src = fetchFromGitHub {
    owner = "morgant";
    repo = "mlvwm";
    rev = finalAttrs.version;
    sha256 = "sha256-ElKmi+ANuB3LPwZTMcr5HEMESjDwENbYnNIGdRP24d0=";
  };

  postPatch = ''
    # gcc15
    substituteInPlace mlvwm/functions.h \
      --replace-fail "void (*action)();" "void (*action)(char *);"
  '';

  strictDeps = true;
  __structuredAttrs = true;
  nativeBuildInputs = [
    gccmakedep
    imake
    installShellFiles
  ];

  buildInputs = [
    libx11
    libxext
    libxpm
  ];

  buildPhase = ''
    (cd man && xmkmf)
    (cd sample_rc && xmkmf)
    (cd mlvwm && xmkmf)
    xmkmf
    make
  '';

  installPhase = ''
    mkdir -p $out/{bin,etc}
    cp mlvwm/mlvwm $out/bin
    cp sample_rc/Mlvwmrc* $out/etc
    runHook postInstall
  '';

  postInstall = ''
    mv man/mlvwm.man man/mlvwm.1
    installManPage man/mlvwm.1
  '';

  meta = {
    homepage = "https://github.com/morgant/mlvwm";
    description = "Macintosh-like Virtual Window Manager";
    license = lib.licenses.mit;
    longDescription = ''
      MLVWM or Macintosh-Like Virtual Window Manager,
      is an FVWM descendant created by Takashi Hasegawa
      in 1997 while studying at Nagoya University and
      was written entirely in the C programming language.
      As its name implies, it attempts to emulate the
      pre-Mac OS X Macintosh look and feel in its layout and window design.
    '';
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.j0hax ];
    mainProgram = "mlvwm";
  };
})
