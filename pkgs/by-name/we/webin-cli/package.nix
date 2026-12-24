{
  lib,
  stdenvNoCC,
  fetchurl,
  jre_headless,
  makeWrapper,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "webin-cli";
  version = "11.0.0";

  # Pin the release JAR because upstream's Gradle build uses dynamic dependency
  # versions and expects a GitLab token for EBI's Maven registry.
  src = fetchurl {
    url = "https://github.com/enasequence/webin-cli/releases/download/${finalAttrs.version}/webin-cli-${finalAttrs.version}.jar";
    hash = "sha256-IgLNds2imcBe6DGBHCEMV08v5/U7KKKCT/LDUyrqSLg=";
  };

  # Keep the JAR intact so Spring Boot can load its bundled dependencies.
  dontUnpack = true;
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  # Webin-CLI requires Java 17 or newer. Wrap the headless runtime so the
  # launcher works independently of the Java version on the user's PATH.
  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/share/java/webin-cli.jar"

    makeWrapper ${lib.getExe jre_headless} "$out/bin/webin-cli" \
      --add-flags "-jar $out/share/java/webin-cli.jar"

    runHook postInstall
  '';

  # Check the installed launcher offline without needing ENA credentials.
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line tool for validating and submitting data to the European Nucleotide Archive";
    homepage = "https://github.com/enasequence/webin-cli";
    changelog = "https://github.com/enasequence/webin-cli/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    maintainers = [ lib.maintainers.brenoslivio ];
    mainProgram = "webin-cli";
    platforms = jre_headless.meta.platforms;
  };
})
