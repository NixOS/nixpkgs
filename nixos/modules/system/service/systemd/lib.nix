# Functions for using modular services with systemd.
#
# Callers:
# - `./system.nix`: `system.services`, system units
# - `./user.nix`: `system.userServices` and `users.users.<name>.services`, user units
{ lib }:

let
  inherit (lib)
    concatLists
    concatMapAttrs
    mapAttrsToList
    ;

  portable-lib = lib.services;
in
rec {
  /**
    Delimit unit name segments with dashes. Ignores empty segments.

    # Inputs

    `before`
    : The first segment of the name.

    `after`
    : The second segment of the name.
  */
  dash =
    before: after:
    if after == "" then
      before
    else if before == "" then
      after
    else
      "${before}-${after}";

  /**
    Make a modular service configuration for systemd.

    # Inputs

    `pkgs`
    : The package set of the service manager.

    `configDataPath`
    : The path with the `configData` files, e.g. `"/etc/system-services"`.
      Services write their files to `<configDataPath>/<unit name>/<file name>`.

    `systemdPackage`
    : The systemd package.

    `extraModules`
    : Modules for the top-level services.
  */
  configure =
    {
      pkgs,
      configDataPath,
      systemdPackage ? pkgs.systemd,
      extraModules ? [ ],
    }:
    portable-lib.configure {
      serviceManagerPkgs = pkgs;
      extraRootModules = [
        ./service.nix
        (import ./config-data-path.nix configDataPath)
      ]
      ++ extraModules;
      extraRootSpecialArgs = {
        inherit systemdPackage;
      };
    };

  /**
    Get the units of one type from a service and its sub-services.

    Returns an attribute set from unit name to unit module. Units of
    sub-services are prefixed by the parent's name, joined with a dash.

    # Inputs

    `unitType`
    : The `service.systemd` attribute, like `"services"` or `"sockets"`.

    `prefix`
    : The service unit name.

    `service`
    : The service configuration.
  */
  makeUnits =
    unitType: prefix: service:
    concatMapAttrs (unitName: unitModule: {
      "${dash prefix unitName}" =
        { ... }:
        {
          imports = [ unitModule ];
        };
    }) service.systemd.${unitType}
    // concatMapAttrs (
      subServiceName: subService: makeUnits unitType (dash prefix subServiceName) subService
    ) service.services;

  /**
    Get the `configData` entries for a service and its sub-services.

    Returns a list of `configData` entries, shaped `{ enable, path, source }`.
  */
  makeConfigData =
    service:
    lib.attrValues (service.configData or { })
    ++ concatLists (mapAttrsToList (_: makeConfigData) service.services);

  /**
    Make `configData` path entries relative to a directory.

    Returns an attribute set from relative path to `{ enable, source }`.

    # Inputs

    `dir`
    : The directory that paths must be in, like `"/etc"`.

    `configData`
    : A list of `configData` entries, as returned by `makeConfigData`.
  */
  relativeConfigData =
    dir: configData:
    lib.listToAttrs (
      map (cfg: {
        name =
          assert lib.assertMsg (lib.hasPrefix "${dir}/" cfg.path)
            "configData path ${cfg.path} is not in ${dir}";
          lib.removePrefix "${dir}/" cfg.path;
        value = {
          inherit (cfg) enable source;
        };
      }) configData
    );

  /**
    Get the units and `configData` entries for an attribute set of services.

    Returns `{ services, sockets, configData }`. `services` and `sockets` are
    attribute sets from unit name to unit module, as definitions of systemd
    service/socket options. `configData` is a list returned by `makeConfigData`.
  */
  toSystemd = services: {
    services = concatMapAttrs (makeUnits "services") services;
    sockets = concatMapAttrs (makeUnits "sockets") services;
    configData = concatLists (mapAttrsToList (_: makeConfigData) services);
  };

  /**
    Get the assertions of an attribute set of services.

    # Inputs

    `loc`
    : The option location of the attribute set, for example `options.system.services.loc`.

    `services`
    : The attribute set of service configurations.
  */
  getAssertions =
    loc: services:
    concatLists (mapAttrsToList (name: portable-lib.getAssertions (loc ++ [ name ])) services);

  /**
    Get the warnings of an attribute set of services.

    # Inputs

    `loc`
    : The option location of the attribute set, for example `options.system.services.loc`.

    `services`
    : The attribute set of service configurations.
  */
  getWarnings =
    loc: services:
    concatLists (mapAttrsToList (name: portable-lib.getWarnings (loc ++ [ name ])) services);
}
