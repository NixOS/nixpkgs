{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "stunner";
  version = "0.5.9";

  src = fetchFromGitHub {
    owner = "firefart";
    repo = "stunner";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JFUk6CJHy5cMQMlT+oJdTbgqtAcXZ2QbDyHj7/SmHGY=";
  };

  vendorHash = "sha256-ul6brV1e4YCVyfiIU+uWezNA8PH3+M6/dVjx5zPuTTo=";

  meta = {
    description = "Test and exploit STUN, TURN and TURN over TCP servers";
    homepage = "https://github.com/firefart/stunner";
    changelog = "https://github.com/firefart/stunner/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.cc-by-nc-sa-40;
    maintainers = with lib.maintainers; [ hougo ];
    mainProgram = "stunner";
  };
})
