{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pstree";
  version = "2.40";

  src = fetchFromGitHub {
    owner = "FredHucht";
    repo = "pstree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zp0HvpCyjY1PisXjPcsjZTpx2nIWSsKYhcwt1TaohxQ=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm0555 pstree -t $out/bin
    install -Dm0444 pstree.1 -t $out/share/man/man1
    runHook postInstall
  '';

  meta = {
    description = "Show the set of running processes as a tree";
    homepage = "https://github.com/FredHucht/pstree";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.booxter ];
    platforms = lib.platforms.unix;
    priority = 10; # Prefer psmisc, which also provides pstree on Linux.
    mainProgram = "pstree";
  };
})
