{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "net-merge";
  version = "0.4.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "net-merge";
    repo = "net-merge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W8B6bTkcxN0Vk4xGq70t4DbbcjCqEwgNoZyIaULCo0M=";
  };

  proxyVendor = true;
  vendorHash = "sha256-dJTBLyA8Z7Grv1W9A3mKUfe20jJk+1XwnY7Eku2J5dg=";

  subPackages = [ "cmd/net-merge" ];

  env.CGO_ENABLED = if stdenv.hostPlatform.isDarwin then 1 else 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    export GOFLAGS=''${GOFLAGS//-trimpath/}
    go test -vet=off -p "$NIX_BUILD_CORES" ./...
    runHook postCheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Use all your network adapters at once: balances connections across Wi-Fi, Ethernet and tethers";
    homepage = "https://github.com/net-merge/net-merge";
    changelog = "https://github.com/net-merge/net-merge/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ levonk ];
    mainProgram = "net-merge";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
