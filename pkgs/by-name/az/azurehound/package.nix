{
  lib,
  stdenv,
  buildGo127Module,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGo127Module (finalAttrs: {
  pname = "azurehound";
  version = "3.1.6";

  src = fetchFromGitHub {
    owner = "SpecterOps";
    repo = "AzureHound";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vl/NtF8kp1XSLLKogy9Q8AmPEAB21y0Xc9FrL7n4ueA=";
  };

  vendorHash = "sha256-aHnAypZztuVsNeph/22ozPNWuvgajjgNZtGBX3FlhFs=";

  nativeInstallCheckInputs = [ versionCheckHook ];

  ldflags = [
    "-s"
    "-X=github.com/SpecterOps/AzureHound/v2/constants/misc.Version=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mv $out/bin/AzureHound $out/bin/$pname
  '';

  # flaky: races a 5ms sleep against a 5ms batch timeout
  checkFlags = [ "-skip=^TestBatch$" ];

  doInstallCheck = false;

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Azure Data Exporter for BloodHound";
    homepage = "https://github.com/SpecterOps/AzureHound";
    changelog = "https://github.com/SpecterOps/AzureHound/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "azurehound";
  };
})
