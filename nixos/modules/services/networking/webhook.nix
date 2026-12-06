{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.webhook;
  defaultUser = "webhook";

  hookFormat = pkgs.formats.json { };

  hookType = types.submodule (
    { name, ... }:
    {
      freeformType = hookFormat.type;
      options = {
        id = mkOption {
          type = types.str;
          default = name;
          description = ''
            The ID of your hook. This value is used to create the HTTP endpoint (`protocol://yourserver:port/prefix/''${id}`).
          '';
        };
        execute-command = mkOption {
          type = types.str;
          description = "The command that should be executed when the hook is triggered.";
        };
      };
    }
  );

  hookFiles =
    mapAttrsToList (name: hook: hookFormat.generate "webhook-${name}.json" [ hook ]) cfg.hooks
    ++ mapAttrsToList (
      name: hook: pkgs.writeText "webhook-${name}.json.tmpl" "[${hook}]"
    ) cfg.hooksTemplated;

in
{
  meta.maintainers = [
    lib.maintainers.quantenzitrone
  ];

  options = {
    services.webhook = {
      enable = mkEnableOption ''
        [Webhook](https://github.com/adnanh/webhook), a server written in Go that allows you to create HTTP endpoints (hooks),
        which execute configured commands for any person or service that knows the URL (and potentially a configured secret)
      '';

      package = mkPackageOption pkgs "webhook" { };
      user = mkOption {
        type = types.str;
        default = defaultUser;
        description = ''
          Webhook will be run under this user.

          If set, you must create this user yourself!
        '';
      };
      group = mkOption {
        type = types.str;
        default = defaultUser;
        description = ''
          Webhook will be run under this group.

          If set, you must create this group yourself!
        '';
      };
      hardening.enable = mkEnableOption ''
        systemd hardening for the webhook systemd unit. Enabling this will
        probably break some workflows.
        The author of this option, quantenzitrone, recommends to have the
        webhook touch a file in /run/webhook and then listen for changes on
        that file with a systemd.path(5) unit that triggers a systemd.service(5)
        of Type=oneshot. Like this:

        ```nix
          {
            services.webhook = {
              enable = true;
              hardening.enable = true;

              hooks.myhook = {
                execute-command = pkgs.writeShellScript "trigger-myhook" "touch /run/webhook/myhook.trigger";
                response = "successfully triggered myhook";
              };
            };

            systemd.paths.myhook = {
              description = "start myhook when /run/webhook/myhook.trigger changes";
              pathConfig.PathModified = "/run/webhook/myhook.trigger";
              wantedBy = [ "multi-user.target" ];
            };

            systemd.services.myhook = {
              serviceConfig = {
                Type = "oneshot";
                # ...
              };

              script = '${""}'
                # ...
              '${""}';
            };
          }
        ```

        You can then harden each oneshot unit for each webhook separately for its specific needs.
      '';
      ip = mkOption {
        type = types.str;
        default = "127.0.0.1";
        description = ''
          The IP webhook should serve hooks on.

          Overwritten by the `listenStream` option.
        '';
      };
      port = mkOption {
        type = types.port;
        default = 9000;
        description = ''
          The port webhook should be reachable from.

          Overwritten by the `listenStream` option.
        '';
      };
      openFirewall = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Open the configured port in the firewall for external ingress traffic.
          Preferably the Webhook server is instead put behind a reverse proxy.

          Incompatible with the `listenStream` option.
        '';
      };
      listenStream = mkOption {
        type = types.str;
        default = "${cfg.ip}:${toString cfg.port}";
        defaultText = "\${config.services.webhook.ip}:\${config.services.webhook.port}";
        example = "/run/webhook/socket";
        description = ''
          Specifies an address for the socket listen on.
          Directly used as `systemd.sockets.webhook.socketConfig.listenStream`.
          See the systemd.socket(5) manpage for detailed information about the syntax.

          Overrides the `ip` and `port` options.
          Incompatible with the `openFirewall` option.
        '';
      };
      enableTemplates = mkOption {
        type = types.bool;
        default = cfg.hooksTemplated != { };
        defaultText = literalExpression "hooksTemplated != {}";
        description = ''
          Enable the generated hooks file to be parsed as a Go template.
          See [the documentation](https://github.com/adnanh/webhook/blob/master/docs/Templates.md) for more information.
        '';
      };
      urlPrefix = mkOption {
        type = types.str;
        default = "hooks";
        description = ''
          The URL path prefix to use for served hooks (`protocol://yourserver:port/''${prefix}/hook-id`).
        '';
      };
      hooks = mkOption {
        type = types.attrsOf hookType;
        default = { };
        example = {
          echo = {
            execute-command = "echo";
            response-message = "Webhook is reachable!";
          };
          redeploy-webhook = {
            execute-command = "/var/scripts/redeploy.sh";
            command-working-directory = "/var/webhook";
          };
        };
        description = ''
          The actual configuration of which hooks will be served.

          Read more on the [project homepage] and on the [hook definition] page.
          At least one hook needs to be configured.

          [hook definition]: https://github.com/adnanh/webhook/blob/master/docs/Hook-Definition.md
          [project homepage]: https://github.com/adnanh/webhook#configuration
        '';
      };
      hooksTemplated = mkOption {
        type = types.attrsOf types.str;
        default = { };
        example = {
          echo-template = ''
            {
              "id": "echo-template",
              "execute-command": "echo",
              "response-message": "{{ getenv "MESSAGE" }}"
            }
          '';
        };
        description = ''
          Same as {option}`hooks`, but these hooks are specified as literal strings instead of Nix values,
          and hence can include [template syntax](https://github.com/adnanh/webhook/blob/master/docs/Templates.md)
          which might not be representable as JSON.

          Template syntax requires the {option}`enableTemplates` option to be set to `true`, which is
          done by default if this option is set.
        '';
      };
      verbose = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to show verbose output.";
      };
      extraArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [ "-secure" ];
        description = ''
          These are arguments passed to the webhook command in the systemd service.
          You can find the available arguments and options in the [documentation][parameters].

          [parameters]: https://github.com/adnanh/webhook/blob/master/docs/Webhook-Parameters.md
        '';
      };
      environment = mkOption {
        type = types.attrsOf types.str;
        default = { };
        description = "Extra environment variables passed to webhook.";
      };
    };
  };

  config = mkIf cfg.enable {
    assertions =
      let
        overlappingHooks = builtins.intersectAttrs cfg.hooks cfg.hooksTemplated;
      in
      [
        {
          assertion = hookFiles != [ ];
          message = "At least one hook needs to be configured for webhook to run.";
        }
        {
          assertion = overlappingHooks == { };
          message = "`services.webhook.hooks` and `services.webhook.hooksTemplated` have overlapping attribute(s): ${concatStringsSep ", " (builtins.attrNames overlappingHooks)}";
        }
        {
          assertion = cfg.openFirewall -> cfg.listenStream == "${cfg.ip}:${toString cfg.port}";
          message = "`services.webhook.openFirewall` is set to `true` but `services.webhook.listenStream` is not its default value.";
        }
      ];

    users.users = mkIf (cfg.user == defaultUser) {
      ${defaultUser} = {
        isSystemUser = true;
        group = cfg.group;
        description = "Webhook daemon user";
      };
    };

    users.groups = mkIf (cfg.user == defaultUser && cfg.group == defaultUser) {
      ${defaultUser} = { };
    };

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ cfg.port ];

    systemd.sockets.webhook = {
      description = "Webhook server socket";
      socketConfig = {
        ListenStream = [ cfg.listenStream ];
        # recommended for ip specific binding (the default)
        FreeBind = true;
        # in case unix sockets are used
        SocketUser = cfg.user;
        SocketGroup = cfg.group;
      };
      wantedBy = [ "multi-user.target" ];
    };

    systemd.services.webhook = {
      description = "Webhook server";
      environment = config.networking.proxy.envVars // cfg.environment;
      serviceConfig = {
        Restart = "on-failure";
        User = cfg.user;
        Group = cfg.group;
        RuntimeDirectory = "webhook";
        ExecStart =
          let
            args = [
              "-urlprefix"
              cfg.urlPrefix
            ]
            ++ concatMap (hook: [
              "-hooks"
              hook
            ]) hookFiles
            ++ optional cfg.enableTemplates "-template"
            ++ optional cfg.verbose "-verbose"
            ++ cfg.extraArgs;
          in
          ''
            ${cfg.package}/bin/webhook ${escapeShellArgs args}
          '';
      }
      // optionalAttrs cfg.hardening.enable {
        ProtectSystem = "strict";
        CapabilityBoundingSet = "";
        RestrictAddressFamilies = "none";
        RestrictNamespaces = true;
        SystemCallFilter = [
          "@system-service"
          "~@resources @privileged"
        ];
        ProtectHostname = true;
        PrivateDevices = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        PrivateUsers = true;
        PrivateNetwork = true;
        ProtectClock = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        ProtectKernelModules = true;
        MemoryDenyWriteExecute = true;
        LockPersonality = true;
        ProtectKernelTunables = true;
        ProtectHome = true;
        RemoveIPC = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        NoNewPrivileges = true;
        PrivateTmp = true;
        SystemCallArchitectures = "native";
      };
    };
  };
}
