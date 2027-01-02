{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  nodejs_26,
}:

buildNpmPackage (finalAttrs: {
  pname = "oneuptime-kubernetes-cost-agent";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/agents/KubernetesCostAgent";

  # Keep the tests out of build/dist
  postPatch = ''
    rm -r Tests
  '';

  nodejs = nodejs_26;

  npmDepsHash = "sha256-k9zOPvl6+s9WAakvzaAVsfL1mM5B0NRZmGGCXRe/eak=";

  npmBuildScript = "compile";

  nativeBuildInputs = [ makeWrapper ];

  installPhase =
    let
      libDir = "$out/lib/oneuptime-kubernetes-cost-agent";
    in
    ''
      runHook preInstall

      install -d ${libDir}
      cp -a build/dist ${libDir}/

      makeWrapper ${lib.getExe nodejs_26} $out/bin/oneuptime-kubernetes-cost-agent \
        --add-flags ${libDir}/dist/Index.js

      runHook postInstall
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Agent that reports Kubernetes workload cost allocations to OneUptime";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime-kubernetes-cost-agent";
    platforms = lib.platforms.linux;
  };
})
