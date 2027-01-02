{
  fetchFromGitHub,
  lib,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "complgen";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "adaszko";
    repo = "complgen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nTcn/l/KKswSFix8Tznl+OPnZMDQxHMXbL+G686m+ds=";
  };

  cargoHash = "sha256-l0apS+Tg5ZPjZvi8WFZSVlKfBuC+JjoQKh9NIDFW0TM=";

  meta = {
    changelog = "https://github.com/adaszko/complgen/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Generate {bash,fish,zsh} completions from a single EBNF-like grammar";
    homepage = "https://github.com/adaszko/complgen";
    license = lib.licenses.gpl3Only;
    mainProgram = "complgen";
    maintainers = with lib.maintainers; [ hythera ];
  };
})
