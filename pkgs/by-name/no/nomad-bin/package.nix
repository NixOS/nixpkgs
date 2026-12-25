{
  lib,
  stdenv,
  fetchzip,
  autoPatchelfHook,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nomad-bin";
  version = "2.1.1";

  src =
    let
      inherit (stdenv.hostPlatform) system;
      selectSystem = attrs: attrs.${system} or (throw "Unsupported system: ${system}");
      suffix = selectSystem {
        x86_64-linux = "linux_amd64";
        aarch64-linux = "linux_arm64";
        aarch64-darwin = "darwin_arm64";
      };
      hash = selectSystem {
        x86_64-linux = "sha256-CNi2h9+hSwQ71KK7S2KbCcqAYbfTzoGJQu3O2O/ZrH4=";
        aarch64-linux = "sha256-5CL+zrihMHDNR2J9xShPB5Db80jIUbFHTEicF90tBQ8=";
        aarch64-darwin = "sha256-0vqH04EkH6b2X7WQzhX1GmR74aAli7WIthL7FcOVChQ=";
      };
    in
    fetchzip {
      url = "https://releases.hashicorp.com/nomad/${finalAttrs.version}/nomad_${finalAttrs.version}_${suffix}.zip";
      stripRoot = false;
      inherit hash;
    };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontFixup = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall
    install -Dm755 nomad $out/bin/nomad
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru.updateScript = ./update-bin.sh;

  meta = {
    description = "Workload orchestrator, HashiCorp's prebuilt binary";
    homepage = "https://www.nomadproject.io/";
    changelog = "https://github.com/hashicorp/nomad/blob/v${finalAttrs.version}/CHANGELOG.md";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.bsl11;
    maintainers = with lib.maintainers; [ dhashs ];
    mainProgram = "nomad";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
