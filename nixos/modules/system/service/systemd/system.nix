{
  lib,
  config,
  options,
  pkgs,
  ...
}:

let
  inherit (lib)
    mkOption
    types
    ;

  systemd-lib = import ./lib.nix { inherit lib; };

  modularServiceConfiguration = systemd-lib.configure {
    inherit pkgs;
    systemdPackage = config.systemd.package;
    configDataPath = "/etc/system-services";
  };

  units = systemd-lib.toSystemd config.system.services;
in
{
  _class = "nixos";

  # First half of the magic: mix systemd logic into the otherwise abstract services
  options = {
    system.services = mkOption {
      description = ''
        A collection of NixOS [modular services](https://nixos.org/manual/nixos/unstable/#modular-services) that are configured as systemd services.
      '';
      type = types.attrsOf modularServiceConfiguration.serviceSubmodule;
      default = { };
      visible = "shallow";
    };
  };

  # Second half of the magic: siphon units that were defined in isolation to the system
  config = {
    assertions = systemd-lib.getAssertions options.system.services.loc config.system.services;

    warnings = systemd-lib.getWarnings options.system.services.loc config.system.services;

    systemd.services = units.services;

    systemd.sockets = units.sockets;

    environment.etc = systemd-lib.relativeConfigData "/etc" units.configData;
  };
}
