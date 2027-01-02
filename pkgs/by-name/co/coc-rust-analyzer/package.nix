{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-rust-analyzer";
  version = "0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "fannheyward";
    repo = "coc-rust-analyzer";
    rev = "fed1ad0f90fad63185af024bee11d1260bd03fe7";
    hash = "sha256-NXqOhOoMpaTnbwr7NHtuRwnXNq7aYHfY3RK5h4jyuXE=";
  };

  npmDepsHash = "sha256-ww6mo6aCpFOR3qa9rXDW5jDexOmAb0vgIFs0airckrw=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Rust-analyzer extension for coc.nvim";
    homepage = "https://github.com/fannheyward/coc-rust-analyzer";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
