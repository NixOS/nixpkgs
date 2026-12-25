{
  config,
  lib,
  pkgs,
  utils,
  ...
}:

let
  inherit (lib)
    concatStringsSep
    literalExpression
    mapAttrsToList
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    mkRemovedOptionModule
    optionalString
    types
    ;

  inherit (utils)
    escapeSystemdExecArgs
    ;

  cfg = config.services.limnoria;

  finalPackage = cfg.package.override {
    inherit (cfg) extraPackages;
  };
in
{
  imports = [
    (mkRemovedOptionModule [ "services" "supybot" ] ''
      The supybot module was renamed to limnoria. Migrate your state directory to /var/lib/private/limnoria and update to services.limnoria.
    '')
  ];

  options = {
    services.limnoria = {
      enable = mkEnableOption "Limnoria, an IRC bot (previously known as Supybot)";

      package = mkPackageOption pkgs "limnoria" { };

      initialConfigFile = mkOption {
        type = types.nullOr types.path;
        description = ''
          Initial configuration file to seed the limnoria configuration.

          This means it is copied to {file}`/var/lib/limnoria/limnoria.cfg`,
          if it does not exist, and then owned by the bot and mutable through
          IRC commands.

          This file can be generated interactively with
          {command}`limnoria-wizard`.
        '';
      };

      plugins = mkOption {
        type = types.attrsOf types.path;
        default = { };
        description = ''
          Extra plugins downloaded under the attribute name into the
          {file}`plugins` directory.

          :::{info}
          Plugins need to be loaded once using the `load` command via IRC or by
          modifying the configuration file.
          :::
        '';
        example = literalExpression ''
          let
            supybot-plugins = pkgs.fetchFromGitHub {
              owner = "ProgVal";
              repo = "Supybot-plugins";
              rev = "ca85f2a6ba7c05c85afef169c49addd46142292e";
              hash = lib.fakeHash;
            };
          in
          {
            Wikipedia = "''${supybot-plugins}/Wikipedia";
            Decide = ./supy-decide;
          }
        '';
      };

      extraArgs = mkOption {
        type = types.attrs;
        default = { };
        description = ''
          Extra arguments passed to the {command}`limnoria` process.
        '';
      };

      extraPackages = mkOption {
        type = types.functionTo (types.listOf types.package);
        default = python3Packages: [ ];
        defaultText = literalExpression "python3Packages: with python3Packages; [ ]";
        example = literalExpression ''
          python3Packages: with python3Packages; [
            lxml
            requests
          ];
        '';
        description = ''
          Extra Python modules to make available to Limnoria.

          This is useful to satisfy plugin dependencies.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ finalPackage ];

    systemd.services.limnoria = {
      aliases = [ "supybot.service" ];
      description = "Limnoria IRC bot";
      documentation = [ "https://limnoria.readthedocs.io" ];
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      preStart = ''
        ${concatStringsSep "\n" (
          mapAttrsToList (name: plugin: ''
            ln -sfn ${toString plugin} plugins/${name}
          '') cfg.plugins
        )}
        ${optionalString (cfg.initialConfigFile != null) ''
          [ -e limnoria.cfg ] || install -m 0640 ${toString cfg.initialConfigFile} limnoria.cfg
        ''}
      '';
      serviceConfig = {
        ExecStart = escapeSystemdExecArgs (
          [
            (lib.getExe finalPackage)
            "limnoria.cfg"
          ]
          ++ lib.cli.toCommandLineGNU { } cfg.extraArgs
        );
        StateDirectory = [
          "limnoria"
          "limnoria/plugins"
        ];
        StateDirectoryMode = "0700";
        WorkingDirectory = "/var/lib/limnoria";
        DynamicUser = true;
        User = "limnoria";
        Group = "limnoria";
        Restart = "on-failure";
        RestartSec = "10s";

        CapabilityBoundingSet = "";
        DeviceAllow = "";
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateMounts = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        SystemCallArchitectures = "native";
        UMask = "0077";
      };
    };
  };
}
