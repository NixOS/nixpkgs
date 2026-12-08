{ lib, fetchFromGitHub }:
rec {
  version = "2.7.9";

  src = fetchFromGitHub {
    owner = "TandoorRecipes";
    repo = "recipes";
    tag = version;
    hash = "sha256-rRfqhSXCYUU3KlBlAYtAtbibGe/nqm4Oe2v12m9xn44=";
  };

  yarnHash = "sha256-Y3eCaVusnVIK6zLY59HNq3k7V0NE6hUuS7gMGBGGpe8=";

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
