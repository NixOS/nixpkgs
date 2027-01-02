{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGo127Module,
  gitMinimal,
  go-mockery,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
buildGo127Module (finalAttrs: {
  pname = "sesh";
  version = "2.40.0";
  __structuredAttrs = true;

  excludedPackages = [ "internal/benchchart" ];

  nativeBuildInputs = [
    go-mockery
    writableTmpDirAsHomeHook
  ];

  src = fetchFromGitHub {
    owner = "joshmedeski";
    repo = "sesh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2LrVqvDY+x6Ixnu/G9V627X9pGbqXOkxZoPyh9+9TUA=";
  };

  # NOTE: prevent crash when getting vendor deps/hash
  overrideModAttrs = _: {
    preBuild = "";
  };

  preBuild = ''
    mockery
  '';

  vendorHash = "sha256-sWsD5KtVewiBfAH7FNAj4F52Gj1GtIult69Wz40fFcA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [ gitMinimal ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-skip=^TestSwitchToRemoteSessionSelectsThroughHostWithAppLabel$"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  meta = {
    description = "Smart multiplexer session manager";
    homepage = "https://github.com/joshmedeski/sesh";
    changelog = "https://github.com/joshmedeski/sesh/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      gwg313
      randomdude
      t-monaghan
      xitonight
    ];
    mainProgram = "sesh";
  };
})
