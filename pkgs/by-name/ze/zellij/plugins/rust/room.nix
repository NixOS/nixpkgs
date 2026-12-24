{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zellij-room";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "rvcas";
    repo = "room";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ntz5k4jWGikwMb/oqgsOytJnzMmhOS03QbzNNBvN+VY=";
  };

  cargoHash = "sha256-fJqoCCmNSDtmk3iHscRv9jPJuUQtpUshsmF8HrEFjHk=";

  meta = {
    description = "Quickly search and switch between tabs";
    homepage = "https://github.com/rvcas/room";
    changelog = "https://github.com/rvcas/room/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rwxae ];
  };
})
