{
  lib,
  buildGoModule,
  fetchFromGitHub,
  olm,
  nix-update-script,
  versionCheckHook,
  testers,
  mautrix-slack,
  # This option enables the use of an experimental pure-Go implementation of
  # the Olm protocol instead of libolm for end-to-end encryption. Using goolm
  # is not recommended by the mautrix developers, but they are interested in
  # people trying it out in non-production-critical environments and reporting
  # any issues they run into.
  withGoolm ? false,
}:
buildGoModule (finalAttrs: {
  pname = "mautrix-slack";
  version = "26.12";
  tag = "v0.2612.0";

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "slack";
    inherit (finalAttrs) tag;
    hash = "sha256-NCec07xOLcm8CP2N8lHDhskdFWO0hYVrUY+csRZ+uMc=";
  };

  vendorHash = "sha256-0zCakzqQUvgGI4WjEz3PcgTJlhbSiQZC/+j3liwRa+s=";

  buildInputs = lib.optional (!withGoolm) olm;
  tags = lib.optional (!withGoolm) "libolm";

  # These tests call slackBlocksToMatrix with a context that has no user login,
  # but GetMentionedMessageURL unconditionally type-asserts it from the context.
  # Upstream's CI never runs `go test`, so the test remains broken.
  # https://github.com/mautrix/slack/blob/v0.2609.1/pkg/msgconv/blocks_test.go#L98
  checkFlags = [ "-skip=TestSlackBlocksToMatrixMessageMention" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = mautrix-slack;
      version = "v${finalAttrs.version}";
    };
  };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Matrix-Slack puppeting bridge";
    homepage = "https://github.com/mautrix/slack";
    changelog = "https://github.com/mautrix/slack/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      BonusPlay
      logn
    ];
    mainProgram = "mautrix-slack";
  };
})
