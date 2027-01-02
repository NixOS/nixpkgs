{
  lib,
  stdenv,
  fetchMavenArtifact,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sqlite-jdbc";
  version = "3.49.1.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchMavenArtifact {
    groupId = "org.xerial";
    artifactId = "sqlite-jdbc";
    version = finalAttrs.version;
    hash = "sha256-XIYJ0so0HeuMb3F3iXS1ukmVx9MtfHyJ2TkqPnLDkpE=";
  };

  installPhase = ''
    runHook preInstall

    install -m444 -D ${finalAttrs.src}/share/java/*${finalAttrs.pname}-${finalAttrs.version}.jar "$out/share/java/${finalAttrs.pname}-${finalAttrs.version}.jar"

    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/xerial/sqlite-jdbc";
    description = "Library for accessing and creating SQLite database files in Java";
    changelog = "https://github.com/xerial/sqlite-jdbc/releases";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ jraygauthier ];
  };
})
