{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-markdownlint";
  version = "0-unstable-2027-01-01";

  src = fetchFromGitHub {
    owner = "fannheyward";
    repo = "coc-markdownlint";
    rev = "1fa44b0be640bcb9424ae6ea0545a3786147bc15";
    hash = "sha256-JzDu7OvJ+vb9X3N/6irmugO6lC9GUlizkApYvSGcMGg=";
  };

  npmDepsHash = "sha256-3+R6Nu4vcin0NYrT55dpkU2NG6QrZsCz5oEPn9kNdfk=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Markdownlint extension for coc.nvim";
    homepage = "https://github.com/fannheyward/coc-markdownlint";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
