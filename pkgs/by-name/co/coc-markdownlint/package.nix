{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-markdownlint";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "fannheyward";
    repo = "coc-markdownlint";
    rev = "efe8c71992e81756164da3e2667e4c4f5916f8bc";
    hash = "sha256-54jdnqySOWyemK9GnDuAbq43yDsQxRp4eu+Rdh6QbSI=";
  };

  npmDepsHash = "sha256-ya6pDl2lyT4o8BdZzeSfsUZ/uzGIriemyyxNvT3j40M=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Markdownlint extension for coc.nvim";
    homepage = "https://github.com/fannheyward/coc-markdownlint";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
