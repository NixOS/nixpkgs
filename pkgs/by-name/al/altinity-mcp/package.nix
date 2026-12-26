{
  fetchFromGitHub,
  buildGoModule,
  lib,
  nix-update-script,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "altinity-mcp";
  version = "1.7.2";
  __structuredAttrs = true;
  src = fetchFromGitHub {
    owner = "Altinity";
    repo = "altinity-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wG7cD0jHjJ7yubaPT3tmArYpd5J8yPGTdI+7y7mfr5I=";
  };

  vendorHash = "sha256-PIqwo4jyxb84MsB+FU7ij582WudNWAYZVm43eelK8uY=";

  # Allow localhost binding in tests on Darwin sandbox (TestJWERejectedBeforeConnection uses httptest).
  __darwinAllowLocalNetworking = true;

  # Integration tests download ClickHouse or extract it from a Docker image.
  checkFlags = [ "-short" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv "$out/bin/jwe_auth" "$out/bin/jwe-token-generator"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    mainProgram = "altinity-mcp";
    maintainers = with lib.maintainers; [ lainiwa ];
    description = "Model Context Protocol (MCP) server for ClickHouse";
    homepage = "https://github.com/Altinity/altinity-mcp";
    changelog = "https://github.com/Altinity/altinity-mcp/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
  };

})
