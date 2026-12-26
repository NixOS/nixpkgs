{
  lib,
  stdenvNoCC,
  fetchzip,
  versionCheckHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "consul-bin";
  version = "2.1.1";

  src =
    let
      inherit (stdenvNoCC.hostPlatform) system;
      selectSystem = attrs: attrs.${system} or (throw "Unsupported system: ${system}");
      suffix = selectSystem {
        x86_64-linux = "linux_amd64";
        aarch64-linux = "linux_arm64";
        i686-linux = "linux_386";
        aarch64-darwin = "darwin_arm64";
      };
      hash = selectSystem {
        x86_64-linux = "sha256-LG/VJPA2F5Y0g73Ywp1l5n5wmeuEx04RLURZbrKrfSE=";
        aarch64-linux = "sha256-fqCh03f4DLJxInAyucubwSsJErtt538axzdYSdzpiDo=";
        i686-linux = "sha256-wYgphJusADGmxaN+V8DXGRl3bRNYcQfmHE+maSdsXNg=";
        aarch64-darwin = "sha256-hPKSm1mBSZsrQBQJwexEvqE1AFaNFVoimFPc9qg8dCc=";
      };
    in
    fetchzip {
      url = "https://releases.hashicorp.com/consul/${finalAttrs.version}/consul_${finalAttrs.version}_${suffix}.zip";
      stripRoot = false;
      inherit hash;
    };

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 consul $out/bin/consul
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru.updateScript = ./update-bin.sh;

  meta = {
    description = "Tool for service discovery, monitoring and configuration (HashiCorp's prebuilt binary)";
    homepage = "https://www.consul.io/";
    changelog = "https://github.com/hashicorp/consul/releases/tag/v${finalAttrs.version}";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.bsl11;
    maintainers = with lib.maintainers; [ dhashs ];
    mainProgram = "consul";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "i686-linux"
      "aarch64-darwin"
    ];
  };
})
