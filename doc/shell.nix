{
  nixpkgs ? null,
}:
(import ./default.nix { inherit nixpkgs; }).shell
