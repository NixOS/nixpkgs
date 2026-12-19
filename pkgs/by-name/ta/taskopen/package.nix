{
  buildNimPackage,
  fetchFromGitHub,
  lib,
  makeWrapper,
}:

buildNimPackage (finalAttrs: {
  pname = "taskopen";
  version = "2.0.3-unstable-2026-05-21";

  src = fetchFromGitHub {
    owner = "jschlatow";
    repo = "taskopen";
    rev = "24a49a369bdfb6cb13fa8e9f288ff4b15a3b01f3";
    sha256 = "sha256-RSaQmyxJumyG2B7hu7l7WBPpDE9M45aKefPN6pnSEhE=";
  };

  nativeBuildInputs = [ makeWrapper ];

  postPatch = ''
    substituteInPlace taskopen.nimble --replace-fail "taskopen" "src/taskopen"
  '';

  # NOTE: generated with nim_lk by fixing regex and unicodedb dependencies to specific revisions.
  #       Otherwise, it locked incorrect versions.
  lockFile = ./lock.json;

  postInstall = ''
    make doc/man/taskopen.1.gz
    make doc/man/taskopenrc.5.gz
    install -Dm644 doc/man/taskopen.1.gz -t $out/share/man/man1
    install -Dm644 doc/man/taskopenrc.5.gz -t $out/share/man/man5

    mkdir -p $out/share/taskopen
    patchShebangs scripts/
    cp -r scripts $out/share/taskopen
    cp -r examples $out/share/taskopen/

    wrapProgram $out/bin/taskopen \
      --prefix PATH : "$out/share/taskopen/scripts"
  '';

  meta = {
    description = "Script for taking notes and open urls with taskwarrior";
    mainProgram = "taskopen";
    homepage = "https://github.com/ValiValpas/taskopen";
    platforms = lib.platforms.all;
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.winpat ];
  };
})
