{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage {
  pname = "coc-pyright";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "fannheyward";
    repo = "coc-pyright";
    # No tagged releases, this commit corresponds to the latest release of the package.
    rev = "9209d32d217fbe6f87ecdc20ece8d5261e0d5353";
    hash = "sha256-/j6rIBrh/bBXH5l2Ywyw9nlkBsmXbghFD5HXCMrrVIM=";
  };

  npmDepsHash = "sha256-a8j3idca2lY5UAhkv5Hym0s1EDnvp/UBNpH7HSXFGBQ=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Pyright extension for coc.nvim";
    homepage = "https://github.com/fannheyward/coc-pyright";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
