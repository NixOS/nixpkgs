{
  stdenv,
  lib,
  fetchzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zld";
  version = "1.3.4";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "https://github.com/michaeleisel/zld/releases/download/${finalAttrs.version}/zld.zip";
    hash = "sha256-w1Pe96sdCbrfYdfBpD0BBXu7cFdW3cpo0PCn1+UyZI8=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp zld $out/bin/

    runHook postInstall
  '';

  meta = {
    description = "Faster version of Apple's linker";
    homepage = "https://github.com/michaeleisel/zld";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = [ lib.maintainers.rgnns ];
    mainProgram = "zld";
    platforms = lib.platforms.darwin;
    hydraPlatforms = [ ];
  };
})
