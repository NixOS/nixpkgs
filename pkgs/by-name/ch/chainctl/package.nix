{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "chainctl";
  version = "0.2.423";

  # Upstream installer: https://edu.chainguard.dev/chainguard/chainctl-usage/how-to-install-chainctl/
  src =
    finalAttrs.passthru.sources.${stdenvNoCC.hostPlatform.system}
      or (throw "chainctl: no binary available for ${stdenvNoCC.hostPlatform.system}");

  __structuredAttrs = true;
  strictDeps = true;

  dontUnpack = true;

  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook
  ];

  installPhase = ''
    runHook preInstall
    install -Dm0755 "$src" "$out/bin/chainctl"

    # chainctl inspects argv[0] and acts as a Docker credential helper when
    # invoked as "docker-credential-cgr".
    ln -s chainctl "$out/bin/docker-credential-cgr"

    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd chainctl \
      --bash <($out/bin/chainctl completion bash) \
      --fish <($out/bin/chainctl completion fish) \
      --zsh  <($out/bin/chainctl completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "version";

  passthru = {
    sources =
      let
        base = "https://dl.enforce.dev/chainctl/${finalAttrs.version}";
      in
      {
        x86_64-linux = fetchurl {
          url = "${base}/chainctl_linux_x86_64";
          hash = "sha256-/Q1V+xxvaKQJLlzLmhkZNz7kvflph5+LpX6jz7loA8M=";
        };
        aarch64-linux = fetchurl {
          url = "${base}/chainctl_linux_arm64";
          hash = "sha256-rm5LSB3RoU/qMQ5nyrDLMpyEo/xkQuoD84Fd8ETpOHg=";
        };
        x86_64-darwin = fetchurl {
          url = "${base}/chainctl_darwin_x86_64";
          hash = "sha256-jXtiB6FtSK7cRsS9xZ6pLILQwKabJm5EzzqfbbktkoA=";
        };
        aarch64-darwin = fetchurl {
          url = "${base}/chainctl_darwin_arm64";
          hash = "sha256-opdYdwQamKzJ/3as/1r2+Djf5ZTaBveP16ZX0vcM1CA=";
        };
      };

    updateScript = ./update.sh;
  };

  meta = {
    description = "Command-line interface for the Chainguard platform";
    homepage = "https://www.chainguard.dev/docs/platform/chainctl";
    downloadPage = "https://www.chainguard.dev/docs/platform/chainctl-usage/how-to-install-chainctl";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ CodeCorrupt ];
    mainProgram = "chainctl";
    platforms = lib.attrNames finalAttrs.passthru.sources;
  };
})
