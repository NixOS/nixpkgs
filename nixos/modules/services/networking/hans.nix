{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.hans;
  hansUser = "hans";

  extraArgsOption = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = ''
      Additional command-line arguments for Hans, added after those set by the
      module.
    '';
    example = [ "-v" ];
  };

  extraConfigOption = lib.mkOption {
    type = lib.types.str;
    default = "";
    description = ''
      Additional command-line arguments for Hans as a single string.
      Deprecated, use `extraArgs` instead.
    '';
    example = "-v";
  };

  passwordFileOption = lib.mkOption {
    type = lib.types.str;
    example = "/run/secrets/hans";
    description = "File that contains the passphrase shared by client and server.";
  };

  deprecatedExtraConfig = path: "${path}.extraConfig is deprecated, use ${path}.extraArgs instead.";
in
{
  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "hans" "server" "ip" ]
      [ "services" "hans" "server" "network" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "hans" "server" "respondToSystemPings" ]
      [ "services" "hans" "server" "respondToPings" ]
    )
  ];

  options = {
    services.hans = {
      package = lib.mkPackageOption pkgs "hans" { };

      clients = lib.mkOption {
        default = { };
        description = ''
          Hans clients. Each attribute defines a systemd service `hans-<name>`
          that runs one client.
        '';
        example = lib.literalExpression ''
          {
            home = {
              server = "192.0.2.1";
              passwordFile = "/run/secrets/hans";
              extraArgs = [ "-v" ];
            };
          }
        '';
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              server = lib.mkOption {
                type = lib.types.str;
                description = "Host name or IP address of the server running Hans.";
                example = "192.0.2.1";
              };

              extraArgs = extraArgsOption;
              extraConfig = extraConfigOption;
              passwordFile = passwordFileOption;
            };
          }
        );
      };

      server = {
        enable = lib.mkEnableOption "the Hans server";

        network = lib.mkOption {
          type = lib.types.str;
          description = ''
            Network prefix of the tunnel subnet, ending in .0.
            The server uses .1 and assigns clients addresses starting at .100.
          '';
          example = "198.51.100.0";
        };

        respondToPings = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Whether Hans answers ordinary pings in place of the kernel. The
            kernel's echo replies are turned off.
          '';
        };

        extraArgs = extraArgsOption;
        extraConfig = extraConfigOption;
        passwordFile = passwordFileOption;
      };
    };
  };

  config = lib.mkIf (cfg.server.enable || cfg.clients != { }) {
    assertions = [
      {
        assertion = !cfg.server.enable || lib.hasSuffix ".0" cfg.server.network;
        message = "services.hans.server.network must end in .0, like 198.51.100.0.";
      }
    ];

    warnings =
      lib.optional (cfg.server.extraConfig != "") (deprecatedExtraConfig "services.hans.server")
      ++ lib.mapAttrsToList (name: _: deprecatedExtraConfig "services.hans.clients.${name}") (
        lib.filterAttrs (_: client: client.extraConfig != "") cfg.clients
      );

    boot.kernel.sysctl = lib.optionalAttrs cfg.server.respondToPings {
      "net.ipv4.icmp_echo_ignore_all" = 1;
    };

    boot.kernelModules = [ "tun" ];

    systemd.services =
      let
        createHansClientService = name: cfg: {
          description = "Hans client - ${name}";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          script = toString [
            "${lib.getExe config.services.hans.package}"
            "-u"
            hansUser
            cfg.extraConfig
            "-c"
            cfg.server
            "--passphrase-file"
            (lib.escapeShellArg cfg.passwordFile)
            (lib.escapeShellArgs cfg.extraArgs)
          ];
          serviceConfig = {
            RestartSec = "30s";
            Restart = "always";
          };
        };
      in
      lib.listToAttrs (
        lib.mapAttrsToList (
          name: value: lib.nameValuePair "hans-${name}" (createHansClientService name value)
        ) cfg.clients
      )
      // {
        hans = lib.mkIf (cfg.server.enable) {
          description = "Hans server";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          script = toString [
            "${lib.getExe cfg.package}"
            "-u"
            hansUser
            cfg.server.extraConfig
            "-s"
            cfg.server.network
            (lib.optionalString cfg.server.respondToPings "-r")
            "--passphrase-file"
            (lib.escapeShellArg cfg.server.passwordFile)
            (lib.escapeShellArgs cfg.server.extraArgs)
          ];
        };
      };

    users.users.${hansUser} = {
      description = "Hans daemon user";
      isSystemUser = true;
    };
  };

  meta.maintainers = with lib.maintainers; [
    friedrich
    paumr
  ];
}
