{
  pkgs ? (import ../ci { inherit nixpkgs; }).docPkgs,
  nixpkgs ? null,
}:

pkgs.callPackage ./doc-support/package.nix { inherit nixpkgs; }
