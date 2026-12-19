{
  lib,
  config,
  options,
  pkgs,
  ...
}:

let
  inherit (lib)
    concatMapAttrs
    mkIf
    mkOption
    types
    concatLists
    mapAttrsToList
    escapeShellArg
    escapeShellArgs
    optionalString
    concatStringsSep
    filterAttrs
    ;

  portable-lib = lib.services;

  dash =
    before: after:
    if after == "" then
      before
    else if before == "" then
      after
    else
      "${before}-${after}";

  makeNixosEtcFiles =
    prefix: service:
    let
      serviceConfigData = lib.mapAttrs' (name: cfg: {
        name =
          assert lib.hasPrefix "/etc/system-services" cfg.path;
          lib.removePrefix "/etc/" cfg.path;
        value = {
          inherit (cfg) enable source;
        };
      }) (service.configData or { });

      subServiceConfigData = concatMapAttrs (
        subServiceName: subService: makeNixosEtcFiles (dash prefix subServiceName) subService
      ) service.services;
    in
    serviceConfigData // subServiceConfigData;

  renderLine = name: value: "${name}=${escapeShellArg value}";

  renderListLine =
    name: values: optionalString (values != [ ]) "${name}=${escapeShellArg (escapeShellArgs values)}";

  renderDepend =
    depend:
    let
      directives = filterAttrs (_: v: v != [ ]) {
        inherit (depend)
          need
          want
          after
          before
          use
          provide
          keyword
          config
          ;
      };
    in
    optionalString (directives != { }) ''
      depend() {
      ${concatStringsSep "\n" (
        mapAttrsToList (kind: values: "  ${kind} ${escapeShellArgs values}") directives
      )}
      }
    '';

  makeScripts =
    prefix: service:
    let
      name = prefix;
      svc = service.openrc.service;
      command = service.openrc.mainCommand;
      commandArgs = service.openrc.mainCommandArgs;
      pidfile = if svc.pidfile == "/run/\${RC_SVCNAME}.pid" then "/run/${name}.pid" else svc.pidfile;
      reloadCommand =
        if service.process.reloadSignal != null then
          if pidfile == null then
            null
          else
            "${pkgs.coreutils}/bin/kill -s ${service.process.reloadSignal} \"$(${pkgs.coreutils}/bin/cat ${escapeShellArg pidfile})\""
        else
          service.process.reloadCommand;

      defaultPath = lib.makeBinPath [
        pkgs.openrc
        pkgs.coreutils
        pkgs.gnugrep
        pkgs.gnused
        pkgs.procps
      ];

      script = pkgs.writeScript "openrc-${name}" ''
        #!${pkgs.openrc}/bin/openrc-run
        export PATH=${defaultPath}''${PATH:+:$PATH}
        ${optionalString (svc.description != "") (renderLine "description" svc.description)}

        command=${escapeShellArg command}
        ${optionalString (
          commandArgs != [ ]
        ) "command_args=${escapeShellArg (escapeShellArgs commandArgs)}"}
        ${optionalString svc.commandBackground "command_background=true"}
        ${optionalString (pidfile != null) (renderLine "pidfile" pidfile)}
        ${optionalString (svc.commandUser != null) (renderLine "command_user" svc.commandUser)}
        ${optionalString (svc.directory != null) (renderLine "directory" svc.directory)}
        ${optionalString (svc.umask != null) (renderLine "umask" svc.umask)}
        ${optionalString (svc.supervisor != null) (renderLine "supervisor" svc.supervisor)}
        ${renderListLine "start_stop_daemon_args" svc.startStopDaemonArgs}
        ${optionalString (svc.outputLog != null) (renderLine "output_log" svc.outputLog)}
        ${optionalString (svc.errorLog != null) (renderLine "error_log" svc.errorLog)}
        ${renderListLine "required_files" svc.requiredFiles}
        ${renderListLine "required_dirs" svc.requiredDirs}

        ${renderDepend svc.depend}

        ${optionalString (reloadCommand != null) ''
          extra_started_commands="reload"

          reload() {
            ebegin "Reloading ${name}"
            ${reloadCommand}
            eend $?
          }
        ''}

        ${svc.extraCommands}
      '';
    in
    {
      "init.d/${name}".source = script;
    }
    // lib.genAttrs (map (runlevel: "runlevels/${runlevel}/${name}") svc.runlevels) (_: {
      source = script;
    })
    // concatMapAttrs (
      subServiceName: subService: makeScripts (dash prefix subServiceName) subService
    ) service.services;

  collectNames =
    prefix: service:
    [ prefix ]
    ++ concatLists (
      mapAttrsToList (
        subServiceName: subService: collectNames (dash prefix subServiceName) subService
      ) service.services
    );

  modularServiceConfiguration = portable-lib.configure {
    serviceManagerPkgs = pkgs;
    baseModules = [ ];
    extraRootModules = [
      ./service.nix
      ./config-data-path.nix
    ];
  };
in
{
  _class = "nixos";

  options = {
    system.modularServices.openrc.enable = lib.mkEnableOption "the OpenRC backend for modular services (`system.services`)";

    system.services = mkOption {
      type = types.attrsOf modularServiceConfiguration.serviceSubmodule;
    };
  };

  config = mkIf config.system.modularServices.openrc.enable {
    assertions = concatLists (
      mapAttrsToList (
        name: cfg: portable-lib.getAssertions (options.system.services.loc ++ [ name ]) cfg
      ) config.system.services
    );

    warnings = concatLists (
      mapAttrsToList (
        name: cfg: portable-lib.getWarnings (options.system.services.loc ++ [ name ]) cfg
      ) config.system.services
    );

    environment.systemPackages = [ pkgs.openrc ];

    environment.etc =
      concatMapAttrs (
        serviceName: topLevelService: makeNixosEtcFiles serviceName topLevelService
      ) config.system.services
      // concatMapAttrs (
        serviceName: topLevelService: makeScripts serviceName topLevelService
      ) config.system.services;

    # Timing trigger only: start OpenRC-managed modular services after basic
    # system initialization. No ExecStop, so systemd shutdown does not tear
    # them down through this unit.
    systemd.services.openrc-modular-services = {
      description = "Start OpenRC-managed modular services";
      wantedBy = [ "multi-user.target" ];
      after = [
        "basic.target"
        "local-fs.target"
        "network.target"
      ];
      wants = [ "network.target" ];
      path = with pkgs; [
        coreutils
        gnugrep
        gnused
        procps
        openrc
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        WorkingDirectory = "/";
        ExecStart =
          let
            allServiceNames = concatLists (mapAttrsToList collectNames config.system.services);
            startCmds = lib.concatMapStringsSep "\n" (n: ''
              ${pkgs.openrc}/bin/rc-service ${escapeShellArg n} start || true
            '') allServiceNames;
          in
          pkgs.writeShellScript "openrc-modular-start" ''
            mkdir -p /run/openrc
            echo default > /run/openrc/softlevel
            ${startCmds}
          '';
      };
    };
  };
}
