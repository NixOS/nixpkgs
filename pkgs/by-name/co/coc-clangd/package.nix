{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-clangd";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "clangd";
    repo = "coc-clangd";
    rev = "c923267424744bed7a124f847e463d926554e701";
    hash = "sha256-T5RnOpSMyoF7eC3grCCjcCHn7TImu3BYNI0XnoFrNf8=";
  };

  npmDepsHash = "sha256-aS7c0nRNuGJij8hx/7HqDh6g5P1NCjjwTTh6qOfRr7E=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "clangd extension for coc.nvim";
    homepage = "https://github.com/clangd/coc-clangd";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
