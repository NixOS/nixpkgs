let
  pkgs = import ../../.. {
    config = { };
    overlays = [ ];
  };

  common = import ./common.nix;
  inherit (common) outputPath;

  devmode = pkgs.writeShellApplication {
    name = "devmode";
    runtimeInputs = [ pkgs.conveyorbelt ];
    text = ''
      set -x
      conveyorbelt "result/${outputPath}" -- nix-build ${toString ../../release.nix} -A manualHTML.${builtins.currentSystem}
    '';
  };
  nixos-render-docs-redirects = pkgs.writeShellScriptBin "redirects" ''${pkgs.lib.getExe pkgs.nixos-render-docs-redirects} --file '${toString ./redirects.json}' "$@"'';
in
pkgs.mkShellNoCC {
  packages = [
    devmode
    nixos-render-docs-redirects
  ];
}
