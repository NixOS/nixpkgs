{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.hydrascale;
  settingsFormat = pkgs.formats.yaml { };
  configFile = settingsFormat.generate "hydrascale.yaml" cfg.settings;
in
{
  meta.maintainers = with lib.maintainers; [ sophronesis ];

  options.services.hydrascale = {
    enable = lib.mkEnableOption "Hydrascale, a daemon that runs several Tailscale tailnets on one host";

    package = lib.mkPackageOption pkgs "hydrascale" { };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = settingsFormat.type;
        options.version = lib.mkOption {
          type = lib.types.int;
          default = 2;
          description = "Schema version of the configuration file.";
        };
      };
      default = { };
      example = lib.literalExpression ''
        {
          tailnets = [
            { id = "work"; }
            {
              id = "homelab";
              control_url = "https://headscale.example.com";
              host_access = true;
            }
          ];
          access = {
            mode = "enforce";
            rules = [
              { from = "work"; to = "internet"; }
              { from = "homelab"; to = "internet"; }
              { from = "host"; to = "homelab"; }
            ];
          };
        }
      '';
      description = ''
        Contents of {file}`/etc/hydrascale/config.yaml`. See the
        [configuration reference](https://github.com/Crank-Git/Hydrascale#configuration-reference)
        for the available keys.

        Hydrascale can rewrite the file at runtime (the web console edits
        local rules, and a file without an `access` key is migrated in place).
        Every activation resets it to the value of this option.

        Do not put credentials here. Auth keys and API credentials belong in
        the root-only file named by `secrets_file`
        (default {file}`/etc/hydrascale/secrets.yaml`).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # the default path, so the CLI (`hydrascale status`, `hydrascale tailscale <id> -- ...`)
    # finds the same file as the daemon
    environment.etc."hydrascale/config.yaml".source = configFile;

    # namespace traffic is forwarded and masqueraded through the host
    boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkDefault 1;

    # host side of the per-tailnet veth pairs (vh<hash>)
    networking.networkmanager.unmanaged = lib.mkIf config.networking.networkmanager.enable [
      "interface-name:vh*"
    ];

    systemd.packages = [ cfg.package ];
    systemd.services.hydrascale = {
      wantedBy = [ "multi-user.target" ];
      reloadTriggers = [ configFile ];
      path = [
        config.services.tailscale.package
        config.systemd.package
        pkgs.iproute2
        pkgs.iptables
        pkgs.procps
      ];
      # the upstream unit runs in /var/lib/hydrascale but does not create it
      serviceConfig.StateDirectory = "hydrascale";
    };
  };
}
