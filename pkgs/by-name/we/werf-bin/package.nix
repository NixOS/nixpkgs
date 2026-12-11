{
  fetchurl,
  installShellFiles,
  lib,
  stdenvNoCC,
  versionCheckHook,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "werf-bin";
  version = "1.2.340";
  __structuredAttrs = true;

  src =
    let
      inherit (stdenvNoCC.hostPlatform) system;
      mkUrl = x: "https://tuf.werf.io/targets/releases/${finalAttrs.version}/${x}/bin/werf";
    in
    {
      aarch64-darwin = fetchurl {
        url = mkUrl "darwin-arm64";
        hash = "sha256-Ra1RNiIk5JzLTM5LRxolmDUjGu2do7ciwX0O4/3sb2Y=";
      };
      aarch64-linux = fetchurl {
        url = mkUrl "linux-arm64";
        hash = "sha256-qzwprPSBJg7y5EPzLFGA7zoXOa9ehJwq6n8ceeqk84E=";
      };
      x86_64-linux = fetchurl {
        url = mkUrl "linux-amd64";
        hash = "sha256-6+NdMSxuETkguipNXw8MMbbktrlrnOGCP5ZU5tK4qgc=";
      };
    }
    .${system} or (throw "Unsupported system: ${system}");

  dontUnpack = true;
  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;

  strictDeps = true;
  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/werf

    runHook postInstall
  '';
  postInstall = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    for shell in bash fish zsh; do
      installShellCompletion \
        --cmd werf \
        --$shell <($out/bin/werf completion --shell=$shell)
    done
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru.updateScript = ./update.sh;

  meta = {
    description = "GitOps delivery tool";
    longDescription = ''
      werf is a CNCF Sandbox CLI tool to implement full-cycle CI/CD to
      Kubernetes easily. werf integrates into your CI system and leverages
      familiar and reliable technologies, such as Git, Dockerfile, Helm, and
      Buildah.
    '';
    homepage = "https://werf.io";
    changelog = "https://github.com/werf/werf/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.azahi ];
    mainProgram = "werf";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
