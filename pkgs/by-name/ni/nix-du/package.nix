{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nixVersions,
  nix ? nixVersions.nix_2_34,
  graphviz,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-du";
  version = "1.2.6";

  src = fetchFromGitHub {
    owner = "symphorien";
    repo = "nix-du";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OnWZLx7PXi9R75w/Y1uFptuqedHUI3N2vMTosDWvRo4=";
  };

  cargoHash = "sha256-XEyUn8/zomFTn6uGYPLmra1rro7N4U9WgeLh1iIpWnA=";

  doCheck = true;
  nativeCheckInputs = [
    nix
    graphviz
  ];

  buildInputs = [
    nix
  ]
  ++ nix.buildInputs;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  meta = {
    description = "Tool to determine which gc-roots take space in your nix store";
    homepage = "https://github.com/symphorien/nix-du";
    license = lib.licenses.lgpl3Only;
    maintainers = [ lib.maintainers.symphorien ];
    platforms = lib.platforms.unix;
    mainProgram = "nix-du";
    changelog = "https://github.com/symphorien/nix-du/blob/v${finalAttrs.version}/CHANGELOG.md";
  };
})
