{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.youtrack;

  toJavaValue =
    x:
    if x == true then
      "true"
    else if x == false then
      "false"
    else
      toString x;

  escapeJavaFlag = x: ''"${lib.escape [ ''"'' ''\'' ] x}"'';

in
{
  imports = [
    (lib.mkRemovedOptionModule
      [
        "services"
        "youtrack"
        "environmentalParameters"
      ]
      ''
        Please instead use dedicated options or `services.youtrack.settings`.
        Setting the listen address is no longer possible.
        YouTrack now always listens on all interfaces.
      ''
    )
    (lib.mkRemovedOptionModule [
      "services"
      "youtrack"
      "generalParameters"
    ] "Please instead use `services.youtrack.settings`.")
    (lib.mkRemovedOptionModule [
      "services"
      "youtrack"
      "maxMemory"
    ] "Please instead use `services.youtrack.jvmOptions`.")
    (lib.mkRemovedOptionModule [
      "services"
      "youtrack"
      "maxMetaspaceSize"
    ] "Please instead use `services.youtrack.jvmOptions`.")
    (lib.mkRemovedOptionModule [
      "services"
      "youtrack"
      "extraParams"
    ] "Please migrate to `services.youtrack.settings`.")
    (lib.mkRemovedOptionModule [
      "services"
      "youtrack"
      "jvmOpts"
    ] "Please migrate to `services.youtrack.jvmOptions`.")
  ];

  options.services.youtrack = {
    enable = lib.mkEnableOption "YouTrack service";

    port = lib.mkOption {
      description = ''
        The port YouTrack will listen on, on all network interfaces.
      '';
      type = lib.types.port;
      default = 8080;
    };

    baseUrl = lib.mkOption {
      description = ''
        The base URL used in links on YouTrack's pages.
      '';
      type = lib.types.str;
      example = "https://youtrack.example.com";
    };

    package = lib.mkPackageOption pkgs "youtrack" { };

    statePath = lib.mkOption {
      description = ''
        Path where the YouTrack state is stored.
      '';
      type = lib.types.path;
      default = "/var/lib/youtrack";
    };

    virtualHost = lib.mkOption {
      description = ''
        Name of the nginx virtual host to use and setup.
        If null, do not setup anything.
      '';
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "youtrack";
    };

    autoUpgrade = lib.mkOption {
      description = ''
        Whether YouTrack should auto upgrade it without showing the upgrade dialog.
      '';
      type = lib.types.bool;
      default = true;
    };

    jvmOptions = lib.mkOption {
      type = lib.types.lines;
      description = ''
        JVM options passed in conf/youtrack.jvmoptions.
      '';
      example = ''
        -Xmx1024m
      '';
      default = "";
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType =
          with lib.types;
          attrsOf (oneOf [
            bool
            int
            str
          ]);
        options = { };
      };
      description = ''
        See <https://www.jetbrains.com/help/youtrack/server/youtrack-java-start-parameters.html>
        for more information.
      '';
      example = lib.literalExpression ''
        {
          secure-mode = "tls";
          "jetbrains.youtrack.disableCheckForUpdate" = true;
          "jetbrains.youtrack.setup.unattended" = true;
        }
      '';
      default = { };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.youtrack =
      let
        jvmoptionsFile = pkgs.writeTextFile {
          name = "youtrack.jvmoptions";
          text = ''
            ${cfg.jvmOptions}
            ${lib.concatStringsSep "\n" (
              lib.mapAttrsToList (name: value: escapeJavaFlag "-D${name}=${toJavaValue value}") cfg.settings
            )}
          '';
        };

      in
      {
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        path = with pkgs; [ unixtools.hostname ];
        preStart = ''
          # This detects old (i.e. <= 2022.3) installations that were not migrated yet
          # and migrates them to the new state directory style
          if [[ -d ${cfg.statePath}/teamsysdata ]] && [[ ! -d ${cfg.statePath}/2022_3 ]]
          then
            mkdir -p ${cfg.statePath}/2022_3
            mv ${cfg.statePath}/teamsysdata ${cfg.statePath}/2022_3
            mv ${cfg.statePath}/.youtrack ${cfg.statePath}/2022_3
          fi
          mkdir -p ${cfg.statePath}/{backups,conf,data,logs,temp}
          # This detects < 2026.3 installations and migrates them.
          if [ -f ${cfg.statePath}/conf/internal/bundle.properties -a -n '${toString cfg.autoUpgrade}' ]; then
            # The RingMigrator wants to migrate some settings to youtrack.jvmoptions so we
            # temporarily allow write access.
            cp --remove-destination \
              "$(readlink -f ${cfg.statePath}/conf/youtrack.jvmoptions)" \
              ${cfg.statePath}/conf/youtrack.jvmoptions
            ${cfg.package.java}/bin/java -cp ${cfg.package}/tools/youtrack-tools.jar \
              jetbrains.youtrack.onprem.migrator.RingMigrator \
              ${cfg.statePath}/conf
            rm ${cfg.statePath}/conf/youtrack.jvmoptions
          fi
          ln -fs ${jvmoptionsFile} ${cfg.statePath}/conf/youtrack.jvmoptions
        '';

        environment = {
          JETBRAINS_YOUTRACK_BASEURL = lib.mkIf (cfg.baseUrl != null) cfg.baseUrl;
          JETBRAINS_YOUTRACK_HOME = cfg.statePath;
          JETBRAINS_YOUTRACK_PORT = toString cfg.port;
          JETBRAINS_YOUTRACK_UPGRADE_BACKUP_CONFIRMED = lib.mkIf cfg.autoUpgrade "true";
          YOUTRACK_SKIP_RING_MIGRATOR = "1";
        };

        serviceConfig = lib.mkMerge [
          {
            Type = "simple";
            User = "youtrack";
            Group = "youtrack";
            Restart = "on-failure";
            ExecStart = "${cfg.package}/bin/entrypoint";
          }
          (lib.mkIf (cfg.statePath == "/var/lib/youtrack") {
            StateDirectory = "youtrack";
          })
        ];
      };

    users.users.youtrack = {
      description = "Youtrack service user";
      isSystemUser = true;
      home = cfg.statePath;
      createHome = true;
      group = "youtrack";
    };

    users.groups.youtrack = { };

    services.nginx = lib.mkIf (cfg.virtualHost != null) {
      upstreams.youtrack.servers."127.0.0.1:${toString cfg.port}" = { };
      virtualHosts.${cfg.virtualHost}.locations = {
        "/" = {
          proxyPass = "http://youtrack";
          extraConfig = ''
            client_max_body_size 10m;
            proxy_http_version 1.1;
            proxy_set_header X-Forwarded-Host $http_host;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };

        "/api/eventSourceBus" = {
          proxyPass = "http://youtrack";
          extraConfig = ''
            proxy_cache off;
            proxy_buffering off;
            proxy_read_timeout 86400s;
            proxy_send_timeout 86400s;
            proxy_set_header Connection "";
            chunked_transfer_encoding off;
            client_max_body_size 10m;
            proxy_http_version 1.1;
            proxy_set_header X-Forwarded-Host $http_host;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };
      };
    };
  };

  meta.doc = ./youtrack.md;
  meta.maintainers = [ lib.maintainers.leona ];
}
