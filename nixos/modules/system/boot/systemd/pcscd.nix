{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.boot.initrd.systemd.pcscd;

  # Avoid requiring polkit and D-Bus during early boot.
  pcscdPackage = pkgs.pcsclite;

  # Use the same driver layout as services.pcscd.
  pluginEnv = pkgs.buildEnv {
    name = "initrd-pcscd-plugins";
    paths = map (p: "${p}/pcsc/drivers") cfg.plugins;
  };

  # Explicitly provide a reader configuration file to prevent
  # pcscd from attempting to parse the entire /etc directory.
  #
  # https://github.com/NixOS/nixpkgs/issues/121088
  readerConf = pkgs.writeText "initrd-reader.conf" "";
in
{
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

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ pkgs.ccid ];
      defaultText = lib.literalExpression "[ pkgs.ccid ]";
      example = lib.literalExpression "[ pkgs.pcsc-cyberjack ]";
      description = ''
        PC/SC reader driver packages available during early boot.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    boot.initrd.services.udev.packages = cfg.plugins;

    boot.initrd.systemd = {
      # Required by the upstream CCID udev rules.
      #
      # Initrd GIDs must be known at build time, unlike dynamically
      # allocated stage-2 GIDs.
      groups.pcscd.gid = cfg.gid;

      storePaths = [
        (lib.getExe pcscdPackage)

        # Some clients dlopen libpcsclite.so by its absolute path. Dependency
        # discovery can omit that unversioned symlink, and the client library
        # itself loads libpcsclite_real.so.1 dynamically.
        (lib.getLib pcscdPackage)

        # Required by glibc for thread unwinding.
        "${lib.getLib pkgs.stdenv.cc.cc}/lib/libgcc_s.so.1"

        pluginEnv
        readerConf
      ]
      ++ cfg.plugins;

      # Reproduce the upstream smartcard.target, shipped by systemd
      # as an example unit rather than an installed system unit.
      #
      # Activated by systemd's smart card reader udev rules.
      targets.smartcard = {
        description = "Smart Card";
        documentation = [ "man:systemd.special(7)" ];
        unitConfig.StopWhenUnneeded = true;
      };

      sockets.pcscd = {
        description = "PC/SC Smart Card Daemon Activation Socket";

        wantedBy = [ "sockets.target" ];

        unitConfig.DefaultDependencies = false;

        socketConfig = {
          ListenStream = "/run/pcscd/pcscd.comm";
          SocketMode = "0600";
          DirectoryMode = "0755";
        };
      };

      services.pcscd = {
        description = "PC/SC Smart Card Daemon";

        requires = [ "pcscd.socket" ];
        after = [ "pcscd.socket" ];

        unitConfig.DefaultDependencies = false;

        environment = {
          PCSCLITE_HP_DROPDIR = pluginEnv;

          # glibc dynamically loads libgcc_s.so.1 for thread unwinding.
          # Including the library alone does not ensure its resolution.
          LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.stdenv.cc.cc ];
        };

        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe pcscdPackage} -f -c ${readerConf}";
          RuntimeDirectory = "pcscd";
          RuntimeDirectoryPreserve = "yes";
        };
      };
    };
  };

  meta.maintainers = [ lib.maintainers.jraygauthier ];
}
