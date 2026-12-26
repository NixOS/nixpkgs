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
  version = "26.11";
  tag = "v0.2611.0";
  hash = "sha256-g8Tx+dkK+OWqchw1laJC8lInhOQk0d17dr4hwZIAqVQ";
  vendorHash = "sha256-1B4e4Ka+IYO1/d0GpGhR85hth3tnPCN7LVuWzyk/x9s=";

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
