{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.pcscd;
  initrdCfg = config.boot.initrd.systemd.pcscd;
  cfgFile = pkgs.writeText "reader.conf" (lib.concatStringsSep "\n\n" cfg.readerConfigs);

  pluginsOption = {
    type = lib.types.listOf lib.types.package;
    defaultText = lib.literalExpression "[ pkgs.ccid ]";
    example = lib.literalExpression "[ pkgs.pcsc-cyberjack ]";
  };

  mkPcscd =
    {
      initrd,
      package,
      plugins,
      extraArgs ? [ ],
    }:
    let
      prefix = lib.optionalString initrd "initrd-";
      pluginEnv = pkgs.buildEnv {
        name = "${prefix}pcscd-plugins";
        paths = map (p: "${p}/pcsc/drivers") plugins;
      };

      args = lib.optionalString (!initrd) " --auto-exit ${lib.escapeShellArgs extraArgs}";
    in
    {
      inherit pluginEnv;

      systemd = {
        packages = [ package ];
        sockets.pcscd.wantedBy = [ "sockets.target" ];
        services.pcscd = {
          environment.PCSCLITE_HP_DROPDIR = pluginEnv;
          serviceConfig.ExecStart = [
            ""
            "${lib.getExe package} --foreground${args}"
          ];
        };
      };
    };

  stage2 = mkPcscd {
    initrd = false;
    inherit (cfg) package plugins extraArgs;
  };

  # Avoid requiring polkit and D-Bus during early boot.
  initrdPackage = pkgs.pcsclite;
  stage1 = mkPcscd {
    initrd = true;
    package = initrdPackage;
    inherit (initrdCfg) plugins;
  };
in
{
  imports = [
    (lib.mkChangedOptionModule
      [ "services" "pcscd" "readerConfig" ]
      [ "services" "pcscd" "readerConfigs" ]
      (
        config:
        let
          readerConfig = lib.getAttrFromPath [ "services" "pcscd" "readerConfig" ] config;
        in
        [ readerConfig ]
      )
    )
  ];

  options.services.pcscd = {
    enable = lib.mkEnableOption "PCSC-Lite daemon, to access smart cards using SCard API (PC/SC)";

    package = (lib.mkPackageOption pkgs "pcsclite" { }) // {
      default = if config.security.polkit.enable then pkgs.pcscliteWithPolkit else pkgs.pcsclite;
      defaultText = lib.literalExpression "if config.security.polkit.enable then pkgs.pcscliteWithPolkit else pkgs.pcsclite";
    };

    plugins = lib.mkOption (
      pluginsOption
      // {
        description = "Plugin packages to be used for PCSC-Lite.";
      }
    );

    readerConfigs = lib.mkOption {
      type = lib.types.listOf lib.types.lines;
      default = [ ];
      example = [
        ''
          FRIENDLYNAME      "Some serial reader"
          DEVICENAME        /dev/ttyS0
          LIBPATH           /path/to/serial_reader.so
          CHANNELID         1
        ''
      ];
      description = ''
        Configuration for devices that aren't hotpluggable.

        See {manpage}`reader.conf(5)` for valid options.
      '';
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra command line arguments to be passed to the PCSC daemon.";
    };

    ignoreReaderNames = lib.mkOption {
      type = lib.types.listOf (lib.types.strMatching "[^:]+");
      default = [ ];
      description = ''
        List of reader name patterns for the PCSC daemon to ignore.

        For more precise control, readers can be ignored through udev rules
        (cf. {option}`services.udev.extraRules`) by setting the
        `PCSCLITE_IGNORE` property, for example:

        ```
        ACTION!="remove|unbind", SUBSYSTEM=="usb", ATTR{idVendor}=="20a0", ENV{PCSCLITE_IGNORE}="1"
        ```
      '';
      example = [
        "Nitrokey"
        "YubiKey"
      ];
    };

    extendReaderNames = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        String to append to every reader name. The special variable `$HOSTNAME`
        will be expanded to the current host name.
      '';
      example = " $HOSTNAME";
    };
  };

  options.boot.initrd.systemd.pcscd = {
    enable = lib.mkEnableOption "PC/SC smart card support in the systemd initrd";

    gid = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 978;
      example = 977;
      description = ''
        GID of the PC/SC group in the initrd, required by the
        CCID udev rules. Independent of the stage-2 PC/SC group.
      '';
    };

    plugins = lib.mkOption (
      pluginsOption
      // {
        default = [ pkgs.ccid ];
        description = "PC/SC reader driver packages available during early boot.";
      }
    );
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      environment.etc."reader.conf.d/nixos.conf" = {
        source = cfgFile;

        # pcscd skips non-regular files when scanning reader.conf.d,
        # including the symlinks environment.etc creates by default.
        mode = "0444";
      };

      environment.systemPackages = [ cfg.package ];

      # Stage 2 adds CCID to user-supplied drivers. In the initrd the
      # plugin list replaces the default so users can omit CCID.
      services.pcscd.plugins = [ pkgs.ccid ];
      services.udev.packages = [ pkgs.ccid ] ++ cfg.plugins;

      systemd = lib.mkMerge [
        stage2.systemd
        {
          services.pcscd.environment = {
            PCSCLITE_FILTER_IGNORE_READER_NAMES = lib.mkIf (cfg.ignoreReaderNames != [ ]) (
              lib.concatStringsSep ":" cfg.ignoreReaderNames
            );

            PCSCLITE_FILTER_EXTEND_READER_NAMES = lib.mkIf (
              cfg.extendReaderNames != null
            ) cfg.extendReaderNames;
          };
        }
      ];

      users.users.pcscd = {
        isSystemUser = true;
        group = "pcscd";
      };
      users.groups.pcscd = { };
    })

    (lib.mkIf initrdCfg.enable {
      boot.initrd.services.udev.packages = initrdCfg.plugins;

      boot.initrd.systemd = lib.mkMerge [
        stage1.systemd
        {
          # CCID udev rules need a group with a GID known at build time.
          groups.pcscd.gid = initrdCfg.gid;

          storePaths = [
            (lib.getExe initrdPackage)

            # Some clients dlopen libpcsclite.so by its absolute path. Dependency
            # discovery can omit that unversioned symlink, and the client library
            # itself loads libpcsclite_real.so.1 dynamically.
            (lib.getLib initrdPackage)

            # Required by glibc for thread unwinding.
            "${lib.getLib pkgs.stdenv.cc.cc}/lib/libgcc_s.so.1"

            stage1.pluginEnv
          ]
          ++ initrdCfg.plugins;

          # Activated by systemd's smart card reader udev rules.
          additionalUpstreamUnits = [ "smartcard.target" ];

          sockets.pcscd = {
            unitConfig.DefaultDependencies = false;

            # The initrd has a pcscd group for udev, but no pcscd user.
            socketConfig = {
              SocketUser = "root";
              SocketGroup = "root";
              SocketMode = "0600";
              DirectoryMode = "0755";
            };
          };

          services.pcscd = {
            after = [ "pcscd.socket" ];
            unitConfig.DefaultDependencies = false;
            serviceConfig.User = "root";

            # The packaged PrivateTmp=yes can order pcscd after
            # systemd-tmpfiles-setup.service. That can deadlock boot if
            # reaching local-fs.target itself requires a smart card.
            serviceConfig.PrivateTmp = "disconnected";

            # glibc dynamically loads libgcc_s.so.1 for thread unwinding.
            # Including the library alone does not ensure its resolution.
            environment.LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.stdenv.cc.cc ];
          };
        }
      ];
    })
  ];

  meta.maintainers = [ lib.maintainers.jraygauthier ];
}
