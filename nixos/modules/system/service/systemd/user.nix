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

  # start user services by default
  userDefaults =
    { lib, ... }:
    {
      _class = "service";
      options.services = mkOption {
        type = types.attrsOf (
          types.submoduleWith {
            modules = [ userDefaults ];
          }
        );
      };
      # override `./service.nix`'s default
      config.systemd.services."".wantedBy = lib.mkOverride 900 [ "default.target" ];
    };

  configure =
    configDataPath:
    systemd-lib.configure {
      inherit pkgs configDataPath;
      systemdPackage = config.systemd.package;
      extraModules = [ userDefaults ];
    };

  globalServices = config.system.userServices;
  globalUnits = systemd-lib.toSystemd globalServices;
in
{
  _class = "nixos";

  options = {
    system.userServices = mkOption {
      description = ''
        A collection of NixOS [modular services](https://nixos.org/manual/nixos/unstable/#modular-services) that are configured as systemd user services.
        The user manager of each user loads these services.
      '';
      type = types.attrsOf (configure "/etc/user-services").serviceSubmodule;
      default = { };
      visible = "shallow";
    };
  };

  config = {
    assertions = systemd-lib.getAssertions options.system.userServices.loc globalServices;

    warnings = systemd-lib.getWarnings options.system.userServices.loc globalServices;

    systemd.user.services = globalUnits.services;

    systemd.user.sockets = globalUnits.sockets;

    environment.etc = systemd-lib.relativeConfigData "/etc" globalUnits.configData;
  };
}
