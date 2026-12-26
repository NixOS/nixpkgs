{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gimoji";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "zeenix";
    repo = "gimoji";
    rev = finalAttrs.version;
    hash = "sha256-jqX4vP4Hewx2eD7x/5JmUU/yu8ocODkQFGGGfNbAs5Y=";
  };

  cargoHash = "sha256-RZ9F6V5+d4FQ27E/JMd9ij+gqelYBw8d+zd26n5Fpkc=";

  meta = {
    description = "Easily add emojis to your git commit messages";
    homepage = "https://github.com/zeenix/gimoji";
    license = lib.licenses.mit;
    mainProgram = "gimoji";
    maintainers = with lib.maintainers; [ a-kenji ];
  };
})
