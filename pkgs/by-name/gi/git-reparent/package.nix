{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  bashNonInteractive,
  git,
  gnused,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "git-reparent";
  version = "0-unstable-2017-09-03";

  src = fetchFromGitHub {
    owner = "MarkLodato";
    repo = "git-reparent";
    rev = "a99554a32524a86421659d0f61af2a6c784b7715";
    sha256 = "0v0yxydpw6r4awy0hb7sbnh520zsk86ibzh1xjf3983yhsvkfk5v";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  # Shebang of git-reparent
  buildInputs = [ bashNonInteractive ];

  dontBuild = true;

  installPhase = ''
    install -m755 -Dt $out/bin git-reparent
  '';

  postFixup = ''
    wrapProgram $out/bin/git-reparent --prefix PATH : "${
      lib.makeBinPath [
        git
        gnused
      ]
    }"
  '';

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    description = "Git command to recommit HEAD with a new set of parents";
    maintainers = [ ];
    license = lib.licenses.gpl2;
    platforms = lib.platforms.unix;
    mainProgram = "git-reparent";
  };
})
