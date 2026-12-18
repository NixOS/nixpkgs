{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.rayfish;
  exe = lib.getExe cfg.package;
  inherit (config.networking) resolvconf;
in
{
  options.services.rayfish = {
    enable = lib.mkEnableOption "Rayfish P2P mesh VPN daemon";

    package = lib.mkPackageOption pkgs "rayfish" { };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to trust the `rayfish0` mesh interface in the firewall and set
        reverse path filtering to loose (`networking.firewall.checkReversePath = "loose"`).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # Rayfish sets non-secret config paths to root:rayfish (0750) when this group exists
    users.groups.rayfish = { };

    systemd.services.rayfish = {
      description = "Rayfish P2P mesh VPN daemon";
      # Stop rayfish before network managers shut down so it can hand DNS back cleanly
      after = [
        "network-pre.target"
        "network-online.target"
        "NetworkManager.service"
        "systemd-resolved.service"
      ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      path =
        (with pkgs; [
          iproute2
          iptables
          nftables
        ])
        ++ lib.optional resolvconf.enable resolvconf.package;

      serviceConfig = {
        Type = "simple";
        ExecStart = "${exe} daemon";
        ExecStopPost = "-${exe} daemon --cleanup";
        Restart = "on-failure";
        RestartSec = 5;
        TimeoutStopSec = 20;
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      checkReversePath = lib.mkDefault "loose";
      trustedInterfaces = [ "rayfish0" ];
    };
  };

  meta.maintainers = pkgs.rayfish.meta.maintainers ++ [ lib.maintainers.malix ];
}
