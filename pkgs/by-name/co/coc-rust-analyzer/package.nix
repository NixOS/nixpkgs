{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-rust-analyzer";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "fannheyward";
    repo = "coc-rust-analyzer";
    rev = "2763eea1bacfe11316f1b6289f7e7742ed2c7e99";
    hash = "sha256-oEkQECXfRhl7EhpvDWtKa9YK7Gur70KUsr3Ta1Jd3mA=";
  };

  npmDepsHash = "sha256-fDOxgUB5aZgKsHwcBQqCVH1MAGHHZyzwnNm32nR19eY=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Rust-analyzer extension for coc.nvim";
    homepage = "https://github.com/fannheyward/coc-rust-analyzer";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
