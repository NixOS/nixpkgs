{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.ntfy-sh;

  settingsFormat = pkgs.formats.yaml { };
in

{
  imports = [
    (lib.mkRemovedOptionModule [
      "services"
      "ntfy-sh"
      "user"
    ] "ntfy-sh is now a DynamicUser service, so a static user is no longer needed.")
    (lib.mkRemovedOptionModule [
      "services"
      "ntfy-sh"
      "group"
    ] "ntfy-sh is now a DynamicUser service, so a static group is no longer needed.")
  ];

  options.services.ntfy-sh = {
    enable = lib.mkEnableOption "[ntfy-sh](https://ntfy.sh), a push notification service";

    package = lib.mkPackageOption pkgs "ntfy-sh" { };

    nginx = {
      enable = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = "Whether to set up an nginx virtual host.";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 2586;
        description = "Internal port for ntfy to listen to.";
      };

      virtualHost = lib.mkOption {
        type = lib.types.nonEmptyStr;
        example = "push.example.com";
        description = "Virtual host to use for nginx.";
      };
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = settingsFormat.type;
        options = {
          base-url = lib.mkOption {
            type = lib.types.str;
            example = "https://ntfy.example";
            description = ''
              Public facing base URL of the service

              This setting is required for any of the following features:
              - attachments (to return a download URL)
              - e-mail sending (for the topic URL in the email footer)
              - iOS push notifications for self-hosted servers
                (to calculate the Firebase poll_request topic)
              - Matrix Push Gateway (to validate that the pushkey is correct)
            '';
          };
        };
      };

      default = { };

      example = lib.literalExpression ''
        {
          listen-http = ":8080";
        }
      '';

      description = ''
        Configuration for ntfy.sh, supported values are [here](https://ntfy.sh/docs/config/#config-options).
      '';
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = "/run/secrets/ntfy";
      description = ''
        Path to a file containing extra ntfy environment variables in the systemd `EnvironmentFile`
        format. Refer to the [documentation](https://docs.ntfy.sh/config/) for config options.

        This can be used to pass secrets such as creating declarative users or token without putting them in the Nix store.
      '';
    };
  };

  config =
    let
      configuration = settingsFormat.generate "server.yml" cfg.settings;

      # ntfy needs CAP_NET_BIND_SERVICE only to listen on a port below 1024.
      # Keep it for an address whose port doesn't parse, and whenever an
      # environment file is used, since that can override the listen settings.
      listenSettings = [
        "listen-http"
        "listen-https"
        "smtp-server-listen"
        "metrics-listen-http"
        "profile-listen-http"
        "experimental-cluster-listen"
      ];
      listenAddresses = lib.concatMap (
        name:
        let
          value = cfg.settings.${name} or null;
        in
        if value == null then
          [ ]
        else if lib.isString value then
          # listen-http takes a comma-separated list, and "-" disables it.
          lib.filter (address: address != "" && address != "-") (map lib.trim (lib.splitString "," value))
        else
          [ value ]
      ) listenSettings;
      isPrivileged =
        address:
        let
          port = if lib.isString address then builtins.match ".*:([0-9]+)" address else null;
        in
        port == null || lib.toInt (lib.head port) < 1024;
      capabilities = lib.optionalString (
        cfg.environmentFile != null || lib.any isPrivileged listenAddresses
      ) "CAP_NET_BIND_SERVICE";
    in
    lib.mkIf cfg.enable {
      # to configure access control via the cli
      environment = {
        etc."ntfy/server.yml".source = configuration;
        systemPackages = [ cfg.package ];
      };

      services.ntfy-sh.settings = {
        auth-file = lib.mkDefault "/var/lib/ntfy-sh/user.db";
        listen-http =
          if cfg.nginx.enable then "[::1]:${toString cfg.nginx.port}" else lib.mkDefault "[::1]:2586";
        attachment-cache-dir = lib.mkDefault "/var/lib/ntfy-sh/attachments";
        cache-file = lib.mkDefault "/var/lib/ntfy-sh/cache-file.db";
      };

      systemd.services.ntfy-sh = {
        description = "Push notifications server";

        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        serviceConfig = {
          ExecStart = "${cfg.package}/bin/ntfy serve -c ${configuration}";
          StateDirectory = "ntfy-sh";
          RuntimeDirectory = "ntfy-sh";
          Restart = "on-failure";

          DynamicUser = true;
          AmbientCapabilities = capabilities;
          PrivateTmp = true;
          NoNewPrivileges = true;
          CapabilityBoundingSet = capabilities;
          ProtectSystem = "full";
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          ProtectControlGroups = true;
          PrivateDevices = true;
          RestrictSUIDSGID = true;
          RestrictNamespaces = true;
          RestrictRealtime = true;
          MemoryDenyWriteExecute = true;
          # Upstream Recommendation
          LimitNOFILE = 20500;
          EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        };
      };

      services.nginx = lib.mkIf cfg.nginx.enable {
        enable = lib.mkDefault true;

        virtualHosts."${cfg.nginx.virtualHost}" = {
          forceSSL = lib.mkDefault true;

          locations."/" = {
            proxyPass = "http://[::1]:${toString cfg.nginx.port}";
            proxyWebsockets = true;
            extraConfig = ''
              proxy_connect_timeout 3m;
              proxy_send_timeout 3m;
              proxy_read_timeout 3m;
              client_max_body_size 0;
            '';
          };
        };
      };
    };
}
