{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "meles";
  version = "0.5.0";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "movray";
    repo = "meles";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9Ubz2SRixa3UxWkKFFJcKF2HIkAsx4b0ScTPAsma14A=";
  };

  vendorHash = "sha256-zeSD+QxtNT2/3HmwCr1eFEo9kRNOHPK7ZN2G/oi/pDo=";

  nativeInstallCheckInputs = [ versionCheckHook ];

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  doInstallCheck = true;

  versionCheckProgramArg = [ "version" ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-skip TestProxyVersionWithConfigHash|TestProxyVersionWithConfigHash/rules_and_config|TestVersioning|TestProxyVersionWithConfigHash/default_options"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Malware scanner for container images: daemonless, layer-aware, ClamAV and YARA";
    homepage = "https://github.com/movray/meles";
    changelog = "https://github.com/movray/meles/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "meles";
  };
})
