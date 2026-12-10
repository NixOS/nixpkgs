{
  lib,
  mkMautrixBridge,
  # This option enables the use of an experimental pure-Go implementation of
  # the Olm protocol instead of libolm for end-to-end encryption. Using goolm
  # is not recommended by the mautrix developers, but they are interested in
  # people trying it out in non-production-critical environments and reporting
  # any issues they run into.
  withGoolm ? false,
}:

mkMautrixBridge {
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
}
