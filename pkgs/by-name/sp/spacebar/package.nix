{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "spacebar";
  version = "1.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cmacrae";
    repo = "spacebar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4LiG43kPZtsm7SQ/28RaGMpYsDshCaGvc1mouPG3jFM=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/share/man/man1/
    cp ./bin/spacebar $out/bin/spacebar
    cp ./doc/spacebar.1 $out/share/man/man1/spacebar.1

    runHook postInstall
  '';

  meta = {
    description = "Minimal status bar for macOS";
    homepage = "https://github.com/cmacrae/spacebar";
    platforms = lib.platforms.darwin;
    maintainers = [ lib.maintainers.cmacrae ];
    mainProgram = "spacebar";
    license = lib.licenses.mit;
  };
})
