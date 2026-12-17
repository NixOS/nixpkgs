{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-clangd";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "clangd";
    repo = "coc-clangd";
    rev = "b74294d526b7f3628c7de91cf936e04ad287a0f9";
    hash = "sha256-w5+9HBR6R0rNHywjEW/uxIdmeZeplNcKHYp3f++PJCE=";
  };

  npmDepsHash = "sha256-m+u2iNBDYp0ECQf2HIfC0JQUPHEZMBfoO0tIWUn4agM=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "clangd extension for coc.nvim";
    homepage = "https://github.com/clangd/coc-clangd";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
