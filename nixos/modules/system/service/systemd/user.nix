{
  lib,
  config,
  options,
  pkgs,
  utils,
  ...
}:

let
  inherit (lib)
    concatLists
    mapAttrsToList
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

  userProfile = userName: "/etc/profiles/per-user/${userName}";

  # A package with the units and `configData` files of the services of one user.
  # The package goes into the profile of the user. The units are in
  # `etc/xdg/systemd/user` of the profile, which is in the `XDG_CONFIG_DIRS` of
  # the user manager. Thus, only the user manager of this user loads the units,
  # and the user manager finds them before the units in `/etc/systemd/user`.
  makeUserPackage =
    userName: services:
    let
      inherit (utils.systemdUtils.lib) generateUnits serviceToUnit socketToUnit;

      units = systemd-lib.toSystemd services;

      evaluated =
        (lib.evalModules {
          modules = [
            {
              options = {
                services = mkOption { type = utils.systemdUtils.types.services; };
                sockets = mkOption { type = utils.systemdUtils.types.sockets; };
                units = mkOption { type = utils.systemdUtils.types.units; };
              };
            }
            (
              { config, ... }:
              {
                services = units.services;
                sockets = units.sockets;
                units =
                  lib.mapAttrs' (n: v: lib.nameValuePair "${n}.service" (serviceToUnit v)) config.services
                  // lib.mapAttrs' (n: v: lib.nameValuePair "${n}.socket" (socketToUnit v)) config.sockets;
              }
            )
          ];
        }).config;

      unitDir = generateUnits {
        type = "user";
        inherit (evaluated) units;
        upstreamUnits = [ ];
        upstreamWants = [ ];
        packages = [ ];
      };

      files = systemd-lib.relativeConfigData (userProfile userName) units.configData;
    in
    pkgs.runCommand "user-services-${userName}" { preferLocalBuild = true; } ''
      mkdir -p $out/etc/xdg/systemd
      cp -rP ${unitDir} $out/etc/xdg/systemd/user
      ${lib.concatStrings (
        mapAttrsToList (
          path: file:
          lib.optionalString file.enable ''
            mkdir -p "$(dirname ${lib.escapeShellArg "${placeholder "out"}/${path}"})"
            ln -s ${lib.escapeShellArg file.source} ${lib.escapeShellArg "${placeholder "out"}/${path}"}
          ''
        ) files
      )}
    '';

  globalServices = config.system.userServices;
  globalUnits = systemd-lib.toSystemd globalServices;

  # The unit file names of a `toSystemd` result.
  unitFileNames =
    units:
    map (n: "${n}.service") (lib.attrNames units.services)
    ++ map (n: "${n}.socket") (lib.attrNames units.sockets);

  # The unit file names in `/etc/systemd/user`, which includes `system.userServices`.
  globalUnitFileNames = unitFileNames {
    services = config.systemd.user.services;
    sockets = config.systemd.user.sockets;
  };

  # A per-user unit with the name of a global unit replaces the global unit for
  # this user. With sub-services, this replaces only some of the units of a
  # service. Thus, we do not allow it.
  clashAssertion =
    userName: user:
    let
      clashes = lib.intersectLists globalUnitFileNames (
        unitFileNames (systemd-lib.toSystemd user.services)
      );
    in
    {
      assertion = clashes == [ ];
      message = ''
        ${
          lib.showOption (
            options.users.users.loc
            ++ [
              userName
              "services"
            ]
          )
        }: these units have the same names as units in `systemd.user`, for example from `system.userServices`: ${
          lib.concatMapStringsSep ", " (n: "`${n}`") clashes
        }.
        Rename the services, so that each unit has a unique name.
      '';
    };
in
{
  _class = "nixos";

  options = {
    system.userServices = mkOption {
      description = ''
        A collection of NixOS [modular services](https://nixos.org/manual/nixos/unstable/#modular-services) that are configured as systemd user services.
        The user manager of each user loads these services.
        To give services to one user only, use [](#opt-users.users._name_.services).
      '';
      type = types.attrsOf (configure "/etc/user-services").serviceSubmodule;
      default = { };
      visible = "shallow";
    };

    users.users = mkOption {
      type = types.attrsOf (
        types.submodule (
          { name, config, ... }:
          {
            options.services = mkOption {
              description = ''
                A collection of NixOS [modular services](https://nixos.org/manual/nixos/unstable/#modular-services) that are configured as systemd user services of this user.
                The units and `configData` files are in the profile of the user, so that only the user manager of this user loads them.
                The unit names must be different from the names of units in `systemd.user`, such as the units of [](#opt-system.userServices).
                To give services to all users, use [](#opt-system.userServices).
              '';
              type = types.attrsOf (configure "${userProfile name}/etc/xdg/user-services").serviceSubmodule;
              default = { };
              visible = "shallow";
            };

            config.packages = lib.mkIf (config.services != { }) [
              (makeUserPackage name config.services)
            ];
          }
        )
      );
    };
  };

  config = {
    assertions =
      systemd-lib.getAssertions options.system.userServices.loc globalServices
      ++ concatLists (
        mapAttrsToList (
          userName: user:
          systemd-lib.getAssertions (
            options.users.users.loc
            ++ [
              userName
              "services"
            ]
          ) user.services
        ) config.users.users
      )
      ++ mapAttrsToList clashAssertion config.users.users;

    warnings =
      systemd-lib.getWarnings options.system.userServices.loc globalServices
      ++ concatLists (
        mapAttrsToList (
          userName: user:
          systemd-lib.getWarnings (
            options.users.users.loc
            ++ [
              userName
              "services"
            ]
          ) user.services
        ) config.users.users
      );

    systemd.user.services = globalUnits.services;

    systemd.user.sockets = globalUnits.sockets;

    environment.etc = systemd-lib.relativeConfigData "/etc" globalUnits.configData;
  };
}
