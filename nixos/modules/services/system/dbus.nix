# D-Bus configuration and system bus daemon.

{
  config,
  lib,
  pkgs,
  ...
}:

let

  cfg = config.services.dbus;

  dbusPathsToLink = [
    "/etc/dbus-1/system.d"
    "/share/dbus-1"
  ];

  # The D-Bus files of all registered packages, without their binaries.
  # This gets installed into system.path, which the buses read.
  registeredPackages = pkgs.buildEnv {
    name = "dbus-registered-packages";
    paths = cfg.packages;
    pathsToLink = dbusPathsToLink;
  };

  serviceDir = if cfg.includeSystemPath then config.system.path else registeredPackages;

  # Only read system.path, so that files from packages that are both
  # installed and registered are read once.
  configDir = pkgs.makeDBusConf.override {
    inherit (cfg) apparmor;
    dbus = cfg.dbusPackage;
    suidHelper = "${config.security.wrapperDir}/dbus-daemon-launch-helper";
    serviceDirectories = [ serviceDir ];
  };

  # Session services still come from system.path via XDG_DATA_DIRS.
  userRestartTriggers = [
    configDir
  ]
  ++ lib.optional (!cfg.includeSystemPath) config.system.path;

  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    mkMerge
    types
    ;

in

{
  options = {

    boot.initrd.systemd.dbus = {
      enable = mkEnableOption "dbus in stage 1" // {
        # TODO: This isn't really necessary, but it avoids a very
        # common red herring error message:
        #
        # $ systemctl ...
        # Failed to connect to system scope bus via local transport: No such file or directory.
        #
        # When systemctl tries and fails to control the system manager
        # over dbus, it fals back to a private bus socket after
        # printing this message. It works, but users often think it is
        # the source of their problem when it isn't.
        default = true;
      };
    };

    services.dbus = {

      enable = mkOption {
        type = types.bool;
        default = false;
        internal = true;
        description = ''
          Whether to start the D-Bus message bus daemon, which is
          required by many other system services and applications.
        '';
      };

      enableConfigCheck = lib.mkEnableOption "checking the config during build time" // {
        default = true;
      };

      dbusPackage = lib.mkPackageOption pkgs "dbus" { };

      brokerPackage = lib.mkPackageOption pkgs "dbus-broker" { };

      implementation = mkOption {
        type = types.enum [
          "dbus"
          "broker"
        ];
        default = "broker";
        description = ''
          The implementation to use for the message bus defined by the D-Bus specification.
          Can be either the classic dbus daemon or dbus-broker, which aims to provide high
          performance and reliability, while keeping compatibility to the D-Bus
          reference implementation.
        '';
      };

      packages = mkOption {
        type = types.listOf types.path;
        default = [ ];
        description = ''
          Packages whose D-Bus configuration files should be made available
          to the D-Bus system-wide and session-wide message bus, without
          installing their binaries. The files in the following directories
          of these packages are linked into the system profile:
          {file}`«pkg»/share/dbus-1/system.d`
          {file}`«pkg»/etc/dbus-1/system.d` (legacy location)
          {file}`«pkg»/share/dbus-1/system-services`
          {file}`«pkg»/share/dbus-1/session.d`
          {file}`«pkg»/share/dbus-1/services`

          The session bus finds session services through
          {env}`XDG_DATA_DIRS`, which also covers user profiles.
        '';
      };

      includeSystemPath = mkOption {
        type = types.bool;
        # Long term this should default to false, see
        # https://github.com/NixOS/nixpkgs/issues/592854.
        default = true;
        description = ''
          Whether dbus reads policies and system services from `system.path`
          in addition to {option}`services.dbus.packages`, for backwards
          compatibility. Services should be registered explicitly in
          {option}`services.dbus.packages` instead. Disabling this prevents
          packages in `system.path` from registering system dbus policies or
          activatable root services implicitly.
        '';
      };

      apparmor = mkOption {
        type = types.enum [
          "enabled"
          "disabled"
          "required"
        ];
        description = ''
          AppArmor mode for dbus.

          `enabled` enables mediation when it's
          supported in the kernel, `disabled`
          always disables AppArmor even with kernel support, and
          `required` fails when AppArmor was not found
          in the kernel.
        '';
        default = "disabled";
      };
    };
  };

  config = mkIf cfg.enable (mkMerge [
    {
      system.switch.inhibitors.dbus-implementation = cfg.implementation;

      environment.etc."dbus-1".source = configDir;

      environment.pathsToLink = dbusPathsToLink;

      users.users.messagebus = {
        uid = config.ids.uids.messagebus;
        description = "D-Bus system message bus daemon user";
        home = "/run/dbus";
        homeMode = "0755";
        group = "messagebus";
      };

      users.groups.messagebus.gid = config.ids.gids.messagebus;

      environment.systemPackages = [
        # Install dbus for dbus tools even when using dbus-broker
        cfg.dbusPackage
        # Expose the D-Bus files of registered packages
        registeredPackages
      ];

      # You still need the dbus reference implementation installed to use dbus-broker
      systemd.packages = [
        cfg.dbusPackage
      ];

      systemd.user.sockets.dbus.wantedBy = [
        "sockets.target"
      ];

      # ensure that all the imported dbus configurations are at least valid XML
      system.checks = lib.mkIf cfg.enableConfigCheck [
        (pkgs.runCommand "check-dbus-config"
          {
            inherit configDir serviceDir;
            nativeBuildInputs = [ pkgs.libxml2.bin ];
          }
          ''
            shopt -s nullglob

            check_path () {
              for path in "$1"/*.conf; do
                xmllint --noout "$(realpath "$path")" \
                  || (echo "d-bus check failed due to invalid XML" && exit 1)
              done
            }

            check_path "$serviceDir/etc/dbus-1/system.d"
            check_path "$serviceDir/share/dbus-1/system.d"
            check_path "$serviceDir/share/dbus-1/session.d"
            check_path "$configDir"

            touch "$out"
          ''
        )
      ];
    }

    (mkIf config.boot.initrd.systemd.dbus.enable {
      boot.initrd.systemd = {
        users.messagebus = { };
        groups.messagebus = { };
        contents."/etc/dbus-1".source = pkgs.makeDBusConf.override {
          inherit (cfg) apparmor;
          dbus = cfg.dbusPackage;
          suidHelper = "/bin/false";
          serviceDirectories = [
            cfg.dbusPackage
            config.boot.initrd.systemd.package
          ];
        };
        packages = [ cfg.dbusPackage ];
        storePaths = [
          "${cfg.dbusPackage}/bin/dbus-daemon"
          "${config.boot.initrd.systemd.package}/share/dbus-1/system-services"
          "${config.boot.initrd.systemd.package}/share/dbus-1/system.d"
        ];
        targets.sockets.wants = [ "dbus.socket" ];

        # Otherwise, dbus waits on cryptsetup, and systemctl says the
        # bus couldn't be found. This isn't an error (systemctl will
        # fall back to a private bus with PID 1), but it's confusing
        # to unaware users.
        services.dbus.unitConfig.DefaultDependencies = false;
        sockets.dbus.unitConfig.DefaultDependencies = false;
      };
    })

    (mkIf (cfg.implementation == "dbus") {
      security.wrappers.dbus-daemon-launch-helper = {
        source = "${cfg.dbusPackage}/libexec/dbus-daemon-launch-helper";
        owner = "root";
        group = "messagebus";
        setuid = true;
        setgid = false;
        permissions = "u+rx,g+rx,o-rx";
      };

      systemd.services.dbus = {
        aliases = [
          # hack aiding to prevent dbus from restarting when switching from dbus-broker back to dbus
          "dbus-broker.service"
        ];
        # Don't restart dbus-daemon. Bad things tend to happen if we do.
        reloadIfChanged = true;
        restartTriggers = [
          configDir
        ];
        environment = {
          LD_LIBRARY_PATH = config.system.nssModules.path;
        };
      };

      systemd.user.services.dbus = {
        aliases = [
          # hack aiding to prevent dbus from restarting when switching from dbus-broker back to dbus
          "dbus-broker.service"
        ];
        # Don't restart dbus-daemon. Bad things tend to happen if we do.
        reloadIfChanged = true;
        restartTriggers = userRestartTriggers;
      };

    })

    (mkIf (cfg.implementation == "broker") {
      environment.systemPackages = [
        cfg.brokerPackage
      ];

      systemd.packages = [
        cfg.brokerPackage
      ];

      # Just to be sure we don't restart through the unit alias
      systemd.services.dbus.reloadIfChanged = true;
      systemd.user.services.dbus.reloadIfChanged = true;

      # NixOS Systemd Module doesn't respect 'Install'
      # https://github.com/NixOS/nixpkgs/issues/108643
      systemd.services.dbus-broker = {
        aliases = [
          # allow other services to just depend on dbus,
          # but also a hack aiding to prevent dbus from restarting when switching from dbus-broker back to dbus
          "dbus.service"
        ];
        unitConfig = {
          # We get errors when reloading the dbus-broker service
          # if /tmp got remounted after this service started
          RequiresMountsFor = [ "/tmp" ];
        };
        # Don't restart dbus. Bad things tend to happen if we do.
        reloadIfChanged = true;
        restartTriggers = [
          configDir
        ];
        environment = {
          LD_LIBRARY_PATH = config.system.nssModules.path;
        };
      };

      systemd.user.services.dbus-broker = {
        aliases = [
          # allow other services to just depend on dbus,
          # but also a hack aiding to prevent dbus from restarting when switching from dbus-broker back to dbus
          "dbus.service"
        ];
        # Don't restart dbus. Bad things tend to happen if we do.
        reloadIfChanged = true;
        restartTriggers = userRestartTriggers;
      };
    })

  ]);
}
