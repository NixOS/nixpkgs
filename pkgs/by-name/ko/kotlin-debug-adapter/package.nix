{
  lib,
  stdenv,
  fetchzip,
  openjdk,
  gradle,
  makeWrapper,
  maven,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kotlin-debug-adapter";
  version = "0.4.4";
  src = fetchzip {
    url = "https://github.com/fwcd/kotlin-debug-adapter/releases/download/${finalAttrs.version}/adapter.zip";
    hash = "sha256-gNbGomFcWqOLTa83/RWS4xpRGr+jmkovns9Sy7HX9bg=";
  };

  strictDeps = true;
  __structuredAttrs = true;
  dontBuild = true;

  installPhase = ''
    mkdir -p $out/lib
    mkdir -p $out/bin
    cp -r lib/* $out/lib
    cp -r bin/* $out/bin
  '';

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];
  buildInputs = [
    openjdk
    gradle
  ];

  postFixup = ''
    wrapProgram "$out/bin/kotlin-debug-adapter" --set JAVA_HOME ${openjdk} --prefix PATH : ${
      lib.strings.makeBinPath [
        openjdk
        maven
      ]
    }
  '';

  meta = {
    description = "Kotlin debug adapter";
    longDescription = ''
      Kotlin/JVM debugging for any editor/IDE using the Debug Adapter Protocol
    '';
    maintainers = with lib.maintainers; [ AhegaHOE ];
    homepage = "https://github.com/fwcd/kotlin-debug-adapter";
    changelog = "https://github.com/fwcd/kotlin-debug-adapter/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    mainProgram = "kotlin-debug-adapter";
  };
})
