# Non-module dependencies (`importApply`)
{ }:

# Service module
{
  lib,
  config,
  options,
  ...
}:
let
  inherit (lib) getExe';
  weztermLib = import ./lib.nix { inherit lib; };
  cfg = config.wezterm;
  package = weztermLib.mkPackage cfg;
in
{
  # https://nixos.org/manual/nixos/unstable/#modular-services
  _class = "service";

  options.wezterm = lib.mkOption {
    default = { };
    description = "A GPU-accelerated cross-platform terminal emulator and multiplexer written by @wez and implemented in Rust";
    type = weztermLib.weztermOptions;
  };

  config = {
    process.argv = [
      (getExe' package "wezterm-mux-server")
      "--foreground"
    ];
  }
  // lib.optionalAttrs (options ? systemd) {
    systemd.service = {
      description = "WezTerm mux server";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      unitConfig.Documentation = "https://wezterm.org/multiplexing.html";
      serviceConfig = {
        DynamicUser = true;
        ExecStart = "${getExe' package "wezterm-mux-server"} --foreground";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
