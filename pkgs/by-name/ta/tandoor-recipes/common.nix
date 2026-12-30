{ lib, fetchFromGitHub }:
rec {
  version = "2.7.12";

  src = fetchFromGitHub {
    owner = "TandoorRecipes";
    repo = "recipes";
    tag = version;
    hash = "sha256-gKsQ9POyQfNtQWvcDJrWSd8I0eC5C/G/nGsDS9mZfbE=";
  };

  yarnHash = "sha256-QToT5YrJ2ebDnA4s7d1SLPZV/7/Zh2a91Shq6TvUMnk=";

  meta = {
    homepage = "https://tandoor.dev/";
    changelog = "https://github.com/TandoorRecipes/recipes/releases/tag/${version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      jvanbruegge
      ryand56
    ];
  };
}
