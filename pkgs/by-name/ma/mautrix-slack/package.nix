{
  lib,
  mkMautrixBridge,
  # Use goolm, the pure-Go implementation of the Olm protocol, for end-to-end
  # encryption. goolm is the default upstream since December 2026; set this to
  # false to use libolm instead.
  withGoolm ? true,
}:

mkMautrixBridge (finalAttrs: {
  pname = "mautrix-slack";
  version = "26.12";
  tag = "v0.2612.0";
  hash = "sha256-NCec07xOLcm8CP2N8lHDhskdFWO0hYVrUY+csRZ+uMc=";
  vendorHash = "sha256-0zCakzqQUvgGI4WjEz3PcgTJlhbSiQZC/+j3liwRa+s=";

  inherit withGoolm;

  # These tests call slackBlocksToMatrix with a context that has no user login,
  # but GetMentionedMessageURL unconditionally type-asserts it from the context.
  # Upstream's CI never runs `go test`, so the test remains broken.
  # https://github.com/mautrix/slack/blob/v0.2609.1/pkg/msgconv/blocks_test.go#L98
  checkFlags = [ "-skip=TestSlackBlocksToMatrixMessageMention" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Matrix-Slack puppeting bridge";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      BonusPlay
      logn
    ];
  };
})
