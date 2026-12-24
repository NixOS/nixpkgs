{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jwtinfo";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "lmammino";
    repo = "jwtinfo";
    rev = "v${finalAttrs.version}";
    hash = "sha256-uWDc/VlCpPYbLQSMKFg4yySlyvAH6hrXrBt07Hk6LxA=";
  };

  cargoHash = "sha256-+TgVynvAVSACV/SjLEW+4VnbFvC5xzluKUCYG4PdC1k=";

  meta = {
    description = "Command-line tool to get information about JWTs";
    homepage = "https://github.com/lmammino/jwtinfo";
    changelog = "https://github.com/lmammino/jwtinfo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ luftmensch-luftmensch ];
    mainProgram = "jwtinfo";
  };
})
