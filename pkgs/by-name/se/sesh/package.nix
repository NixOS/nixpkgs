{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGo127Module,
  go-mockery,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
buildGo127Module (finalAttrs: {
  pname = "sesh";
  version = "2.39.0";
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
    hash = "sha256-GOarTdIel5txY0+1Bu2Pjq9SX+DiwMIOM/Yf6/qBan8=";
  };

  # NOTE: prevent crash when getting vendor deps/hash
  overrideModAttrs = _: {
    preBuild = "";
  };

  preBuild = ''
    mockery
  '';

  vendorHash = "sha256-q0Epbh69ASkV/KJSKoKzvbUL27OK36YXEuBUPpnB4Eo=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  __darwinAllowLocalNetworking = true;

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
