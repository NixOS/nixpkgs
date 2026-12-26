{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  aws-lc,
  gh,
  git,
  jujutsu,
  nix,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "nixbox-cli";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "SINGH-RAJVEER";
    repo = "nixbox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Qu49MUl0W0Xx5J0qndqo+cQQzlE99H7NsNyZRaMmVC0=";
  };

  cargoDepsName = "nixbox-${finalAttrs.version}";
  cargoHash = "sha256-0otLI6lWXZv0sP1LAWvP7h7vu8xBi0ADPBdQ2I6jJiM=";

  cargoBuildFlags = [
    "-p"
    "nixbox-cli"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "-p"
    "nixbox-cmd"
  ];

  strictDeps = true;
  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [ aws-lc ];
  nativeCheckInputs = [
    git
    jujutsu
  ];

  postFixup = ''
    for executable in nixbox-cli nb; do
      wrapProgram "$out/bin/$executable" \
        --suffix PATH : ${
          lib.makeBinPath [
            gh
            git
            jujutsu
            nix
          ]
        }
    done
  '';

  meta = {
    description = "Command-line package manager for NixOS and Home Manager";
    homepage = "https://github.com/SINGH-RAJVEER/nixbox";
    changelog = "https://github.com/SINGH-RAJVEER/nixbox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rajveer ];
    mainProgram = "nixbox-cli";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
