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

  pname = "nixbox-tui";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "SINGH-RAJVEER";
    repo = "nixbox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Qu49MUl0W0Xx5J0qndqo+cQQzlE99H7NsNyZRaMmVC0=";
  };

  cargoHash = "sha256-0otLI6lWXZv0sP1LAWvP7h7vu8xBi0ADPBdQ2I6jJiM=";

  cargoBuildFlags = [
    "-p"
    "nixbox-tui"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  strictDeps = true;
  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [ aws-lc ];
  nativeCheckInputs = [ git ];

  postFixup = ''
    wrapProgram "$out/bin/nixbox" \
      --suffix PATH : ${
        lib.makeBinPath [
          gh
          git
          jujutsu
          nix
        ]
      }
  '';

  meta = {
    description = "Terminal UI for managing packages in NixOS and Home Manager configurations";
    homepage = "https://github.com/SINGH-RAJVEER/nixbox";
    changelog = "https://github.com/SINGH-RAJVEER/nixbox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rajveer ];
    mainProgram = "nixbox";
    platforms = lib.platforms.linux;
  };
})
