{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:
# https://github.com/crazy-max/diun/blob/ea870be0b9838e6388e4662855dad6bf28ca07f1/Dockerfile#L3
buildGo127Module (finalAttrs: {
  pname = "diun";
  version = "4.34.0";

  src = fetchFromGitHub {
    owner = "crazy-max";
    repo = "diun";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5mQ5yP3UihgswGaqvbuxmNYI76puIpMfnIB5VRby+4w=";
  };
  vendorHash = null;

  # upstream disable CGO in release build
  # https://github.com/crazy-max/diun/blob/76c0fe99212adc58d6a3433bbcde1ffa9fb879c4/Dockerfile#L11
  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  # these tests require the integration build tag and external services
  excludedPackages = [ "test/integration" ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  postInstall = ''
    mv $out/bin/cmd $out/bin/diun
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI application to receive notifications when a Docker image is updated on a Docker registry";
    homepage = "https://crazymax.dev/diun";
    changelog = "https://crazymax.dev/diun/changelog";
    license = lib.licenses.mit;
    mainProgram = "diun";
    maintainers = with lib.maintainers; [ Sped0n ];
    platforms = lib.platforms.unix;
  };
})
