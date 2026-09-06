{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  nodejs_26,
}:

buildNpmPackage (finalAttrs: {
  pname = "oneuptime-kubernetes-log-tailer";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/agents/KubernetesLogTailer";

  nodejs = nodejs_26;

  npmDepsHash = "sha256-gAr+idBnMq9LLzaxs78zmY/n03sDon00XpuV8NHrQi4=";

  npmBuildScript = "compile";

  # Prevent inclusion of dev deps since we override installPhase
  npmFlags = [ "--omit=dev" ];

  nativeBuildInputs = [ makeWrapper ];

  installPhase =
    let
      libDir = "$out/lib/oneuptime-kubernetes-log-tailer";
    in
    ''
      runHook preInstall

      install -d ${libDir}
      cp -a build/dist node_modules ${libDir}/

      makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-kubernetes-log-tailer \
        --add-flags ${libDir}/dist/Index.js

      runHook postInstall
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Agent that forwards Kubernetes pod logs to OneUptime via OTLP";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime-kubernetes-log-tailer";
    platforms = lib.platforms.linux;
  };
})
