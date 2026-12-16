{
  lib,
  stdenvNoCC,
}:

# The only reason this package exists is to pass nixpkgs-vet validations.
# The actual plugin set lives in ./plugins.nix and is exposed as
# `obs-studio-plugins` from all-packages.nix.
stdenvNoCC.mkDerivation {
  pname = "obs-studio-plugin-set";
  version = "0";

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out

    runHook postInstall
  '';

  meta = {
    description = "Dummy package for the OBS Studio plugin set";
    # nixpkgs-merge-bot needs this package to evaluate cleanly so that
    # members of the teams listed here can merge PRs for individual plugins.
    platforms = lib.platforms.all;
    teams = [ lib.teams.obs ];
    maintainers = [ ];
  };
}
