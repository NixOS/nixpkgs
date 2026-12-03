{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  jdk_headless,
  testers,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "quarkus-cli";
  version = "4.0.1";

  src = fetchurl {
    url = "mirror://maven/io/quarkus/quarkus-cli/${finalAttrs.version}/quarkus-cli-${finalAttrs.version}-runner.jar";
    hash = "sha256-wV9OLpO6LpzUjE0lL9g5VV+0Y/oMhG32hV/dRLw5LAc=";
  };

  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{lib,bin}
    cp "$src" "$out/lib/quarkus-cli-${finalAttrs.version}-runner.jar"

    makeWrapper ${jdk_headless}/bin/java $out/bin/quarkus \
          --add-flags "-classpath $out/lib/quarkus-cli-${finalAttrs.version}-runner.jar" \
          --add-flags "-Dapp.name=quarkus" \
          --add-flags "-Dapp-pid='\$\$'" \
          --add-flags "-Dapp.repo=$out/lib" \
          --add-flags "-Dapp.home=$out" \
          --add-flags "-Dbasedir=$out" \
          --add-flags "io.quarkus.cli.Main"

    runHook postInstall
  '';

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "Kubernetes-native Java framework tailored for GraalVM and HotSpot, crafted from best-of-breed Java libraries and standards";
    homepage = "https://quarkus.io";
    changelog = "https://github.com/quarkusio/quarkus/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.vinetos ];
    platforms = lib.platforms.all;
    mainProgram = "quarkus";
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
  };
})
