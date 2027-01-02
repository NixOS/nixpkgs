{
  lib,
  stdenv,
  fetchFromGitHub,
  git,
  gradle_9,
  jdk21,
  jdk21_headless,
  makeWrapper,
  versionCheckHook,
}:

let
  gradle = gradle_9.override {
    javaToolchains = [ jdk21 ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "cdxgen-kosi";
  version = "4.7.2";

  src = fetchFromGitHub {
    owner = "cdxgen";
    repo = "cdxgen-plugins-bin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cxm/RQzmE5bRBtAetHcckx16h82sxLdyNnRZaH2NttI=";
  };

  sourceRoot = "${finalAttrs.src.name}/thirdparty/kosi";

  postPatch = ''
        substituteInPlace modules/kosi-cli/build.gradle.kts \
          --replace-fail 'providers.exec {
        commandLine("git", "rev-parse", "HEAD")
        isIgnoreExitValue = true
    }.standardOutput.asText.map { it.trim().ifEmpty { "unknown" } }' 'providers.provider { "${finalAttrs.src.tag}" }'
        substituteInPlace build.gradle.kts \
          --replace-fail 'jvmArgs(HEADLESS_JVM_ARGS)' 'maxHeapSize = "4g"; jvmArgs(HEADLESS_JVM_ARGS)'
  '';

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  mitmCache = gradle.fetchDeps {
    pkg = finalAttrs.finalPackage;
    data = ./deps.json;
  };

  strictDeps = true;
  __structuredAttrs = true;

  gradleBuildTask = ":kosi-cli:kosiFatJar";

  nativeCheckInputs = [ git ];

  # Unit/integration tests pass across all modules; exclude :kosi-bench:test
  # which runs heavy full-corpus benchmark gates and JDK-sensitive golden
  # counters (DepthReportTest).
  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk21}"
    "-Pkosi.testHeapGb=4"
    "-x"
    ":kosi-bench:test"
  ];

  doCheck = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 modules/kosi-cli/build/dist/kosi-all.jar "$out/share/kosi/kosi-all.jar"
    mkdir -p "$out/bin"
    makeWrapper ${lib.getExe jdk21_headless} "$out/bin/kosi" \
      --add-flags "-Djava.awt.headless=true -jar $out/share/kosi/kosi-all.jar"

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # mitm-cache setup hook reserves a loopback port via ephemeral-port-reserve.
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Kotlin source inspector emitting call graphs and data-flow slices for cdxgen and dep-scan";
    homepage = "https://github.com/cdxgen/cdxgen-plugins-bin/tree/main/thirdparty/kosi";
    changelog = "https://github.com/cdxgen/cdxgen-plugins-bin/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    mainProgram = "kosi";
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
})
