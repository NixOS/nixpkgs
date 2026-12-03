{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.miniupnpd;
  configFile = pkgs.writeText "miniupnpd.conf" ''
    ext_ifname=${cfg.externalInterface}
    enable_natpmp=${boolToYesNo cfg.natpmp}
    enable_upnp=${boolToYesNo cfg.upnp}

    ${concatMapStrings (range: ''
      listening_ip=${range}
    '') cfg.internalIPs}

    upnp_table_name=miniupnpd
    upnp_nat_table_name=miniupnpd

    ${cfg.appendConfig}
  '';
  miniupnpd = pkgs.miniupnpd-nftables;

  # The following is omitted because it's expected that the firewall is to be responsible for it.
  #
  # chain forward {
  #   type filter hook forward priority filter; policy drop;
  #   jump miniupnpd
  # }
  #
  # Otherwise, it quickly gets ugly with (potentially) two forward chains with "policy drop".
  # This means the chain "miniupnpd" never actually gets triggered and is simply there to satisfy
  # miniupnpd. If you're doing it yourself (without networking.firewall), the easiest way to get
  # it to work is adding a rule "ct status dnat accept" - this is what networking.firewall does.
  # If you don't want to simply accept forwarding for all "ct status dnat" packets, override
  # upnp_table_name with whatever your table is, create a chain "miniupnpd" in your table and
  # jump into it from your forward chain.
  tableContent = ''
    chain miniupnpd {}
    chain prerouting_miniupnpd {
      type nat hook prerouting priority dstnat; policy accept;
    }
    chain postrouting_miniupnpd {
      type nat hook postrouting priority srcnat; policy accept;
    }
  '';

  # The iptables based firewall is backed by nf_tables as well, so our table
  # can live next to it without switching the whole host to nftables.
  standaloneRuleset = pkgs.writeText "miniupnpd.nft" ''
    table inet miniupnpd
    delete table inet miniupnpd
    table inet miniupnpd {
    ${tableContent}
    }
  '';
  nft = lib.getExe pkgs.nftables;
in
{
  options = {
    services.miniupnpd = {
      enable = mkEnableOption "MiniUPnP daemon";

      externalInterface = mkOption {
        type = types.str;
        description = ''
          Name of the external interface.
        '';
      };

      internalIPs = mkOption {
        type = types.listOf types.str;
        example = [
          "192.168.1.1/24"
          "enp1s0"
        ];
        description = ''
          The IP address ranges to listen on.
        '';
      };

      natpmp = mkEnableOption "NAT-PMP support";

      upnp = mkOption {
        default = true;
        type = types.bool;
        description = ''
          Whether to enable UPNP support.
        '';
      };

      appendConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines appended to the MiniUPnP config.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    networking.nftables.tables.miniupnpd = lib.mkIf config.networking.nftables.enable {
      family = "inet";
      content = tableContent;
    };

    systemd.services.miniupnpd = {
      description = "MiniUPnP daemon";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        ExecStart = "${miniupnpd}/bin/miniupnpd -f ${configFile}";
        PIDFile = "/run/miniupnpd.pid";
        Type = "forking";
      }
      // lib.optionalAttrs (!config.networking.nftables.enable) {
        ExecStartPre = "${nft} -f ${standaloneRuleset}";
        ExecStopPost = "-${nft} delete table inet miniupnpd";
      };
    };
  };
}
