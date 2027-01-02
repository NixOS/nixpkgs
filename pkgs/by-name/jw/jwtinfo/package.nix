{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jwtinfo";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "lmammino";
    repo = "jwtinfo";
    rev = "v${finalAttrs.version}";
    hash = "sha256-BZkemRBdC0c0aqjb5yRpBC1YY7KcnNynY+0Z1abTIF4=";
  };

  cargoHash = "sha256-6aZHhJFzdQsDQizA5x/JPez8uVqAHkM+Va0L7wXzqzk=";

  meta = {
    description = "Command-line tool to get information about JWTs";
    homepage = "https://github.com/lmammino/jwtinfo";
    changelog = "https://github.com/lmammino/jwtinfo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ luftmensch-luftmensch ];
    mainProgram = "jwtinfo";
  };
})
