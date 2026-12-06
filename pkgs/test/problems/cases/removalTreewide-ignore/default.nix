{ nixpkgs }:
let
  pkgs = import nixpkgs {
    system = "x86_64-linux";
    overlays = [ ];
    config = {
      problems.handlers.to-be-removed.removalTreewide = "ignore";
    };
  };

  to-be-removed = pkgs.stdenvNoCC.mkDerivation {
    pname = "to-be-removed";
    version = "0";
    meta.problems.removalTreewide.message = "Package to be removed.";
  };
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "leaf";
  version = "0";
  buildInputs = [ to-be-removed ];
}
