{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.tangled-knot;

  inherit (lib)
    literalExpression
    mkEnableOption
    mkOption
    mkPackageOption
    types
    ;

  settingsFormat = pkgs.formats.toml { };

  addrType = types.strMatching "^([[][0-9a-fA-F:]+[]]|[^:]+):[0-9]+$";

  portOf = addr: lib.toInt (lib.last (lib.splitString ":" addr));
  hostOf = addr: lib.concatStringsSep ":" (lib.init (lib.splitString ":" addr));
  isLoopback =
    addr:
    lib.elem (hostOf addr) [
      "127.0.0.1"
      "[::1]"
      "localhost"
    ];

  inherit (cfg.settings) server tls;

  sshPort = portOf server.ssh_listen_addr;
  listenPort = portOf server.listen_addr;
  internalPort = portOf server.internal_listen_addr;

  tlsEnabled = tls.acme_enabled || tls.cert_path != null;

  publicTcpPorts =
    lib.optional (!isLoopback server.ssh_listen_addr) sshPort
    ++ lib.optional (!isLoopback server.listen_addr) listenPort
    ++ lib.optional (tls.mtls_enabled && !isLoopback server.internal_listen_addr) internalPort;

  publicUdpPorts = lib.optional (
    tlsEnabled && tls.http3 && !isLoopback server.listen_addr
  ) listenPort;

  bindsPrivilegedPort = lib.any (port: port < 1024) (
    [
      sshPort
      listenPort
    ]
    ++ lib.optional tls.mtls_enabled internalPort
  );

  stateDirs = lib.unique (
    [
      cfg.stateDir
      cfg.settings.repo.scan_path
      cfg.settings.lfs.store_path
    ]
    ++ lib.optional tls.acme_enabled tls.acme_cache_dir
  );

  keyDirs = lib.subtractLists stateDirs (
    lib.unique [
      (dirOf cfg.settings.secrets.sealed_key_file)
      (dirOf server.ssh_host_key_file)
    ]
  );

  usesHomePath = lib.any (
    path:
    lib.any (prefix: lib.hasPrefix prefix "${path}/") [
      "/home/"
      "/root/"
    ]
  ) (stateDirs ++ keyDirs);

  rendered = settingsFormat.generate "knot.toml" (
    lib.filterAttrs (_: value: value != { }) (
      lib.filterAttrsRecursive (_: value: value != null) cfg.settings
    )
  );

  configFile =
    if pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform then
      pkgs.runCommand "knot-config.toml" { nativeBuildInputs = [ cfg.package ]; } ''
        knot-server --config ${rendered} validate --config-only
        ln -s ${rendered} $out
      ''
    else
      rendered;
in
{
  options.services.tangled-knot = {
    enable = mkEnableOption "the Tangled knot git server";

    package = mkPackageOption pkgs "tangled-knot" { };

    user = mkOption {
      type = types.str;
      default = "knot";
      description = "User the knot runs as and the owner of the repositories.";
    };

    group = mkOption {
      type = types.str;
      default = "knot";
      description = "Group the knot runs as.";
    };

    stateDir = mkOption {
      type = types.path;
      default = "/var/lib/knot";
      description = "Directory the knot stores its repositories, sealed key, and SSH host key in.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to open the port of each listen address that isn't loopback,
        plus the matching UDP port when HTTP/3 is served over TLS.
      '';
    };

    environmentFile = mkOption {
      type = types.path;
      example = "/run/secrets/knot.env";
      description = ''
        Environment file as defined in {manpage}`systemd.exec(5)`.

        It must set the base64-encoded master key (at least 32 bytes) in the variable
        named by {option}`services.tangled-knot.settings.secrets.master_key_env`,
        which unseals the knot's signing key. Losing it makes every sealed key unreadable.
        Generate one with `openssl rand -base64 32`.

        Every `KNOT_*` variable it sets also overrides the matching key in
        {option}`services.tangled-knot.settings`.
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options = {
          server = {
            hostname = mkOption {
              type = types.str;
              example = "knot.example.com";
              description = "Public hostname, which is also the knot's `did:web` identity.";
            };

            admins = mkOption {
              type = types.nonEmptyListOf types.str;
              example = [ "did:plc:abcdefghijklmnopqrstuvwx" ];
              description = ''
                DIDs with knot admin authority.
                The knot reports the first entry as its service owner.
              '';
            };

            listen_addr = mkOption {
              type = addrType;
              default = "127.0.0.1:5555";
              description = ''
                Address the HTTP surface listens on.
                The default suits a reverse proxy in front of the knot.
              '';
            };

            internal_listen_addr = mkOption {
              type = addrType;
              default = "[::1]:5444";
              description = ''
                Address the mTLS admin surface listens on when
                {option}`services.tangled-knot.settings.tls.mtls_enabled` is set.
              '';
            };

            ssh_listen_addr = mkOption {
              type = addrType;
              default = "[::]:2222";
              description = ''
                Address the knot's own SSH server listens on.
                Moving this to port 22 collides with {option}`services.openssh`
                unless that also moves.
              '';
            };

            ssh_host_key_file = mkOption {
              type = types.path;
              default = "${cfg.stateDir}/ssh_host_key";
              defaultText = literalExpression ''"''${config.services.tangled-knot.stateDir}/ssh_host_key"'';
              description = ''
                Private SSH host key the knot presents.
                The knot creates one on first start when the file is absent.
              '';
            };
          };

          acl.admission = mkOption {
            type = types.enum [
              "closed"
              "open"
            ];
            default = "closed";
            description = "Whether repository creation needs knot membership.";
          };

          repo.scan_path = mkOption {
            type = types.path;
            default = "${cfg.stateDir}/repos";
            defaultText = literalExpression ''"''${config.services.tangled-knot.stateDir}/repos"'';
            description = "Directory the knot serves repositories from.";
          };

          git.object_format = mkOption {
            type = types.enum [
              "sha1"
              "sha256"
            ];
            default = "sha256";
            description = "Object format for repositories the knot creates.";
          };

          secrets = {
            sealed_key_file = mkOption {
              type = types.path;
              default = "${cfg.stateDir}/sealed-keys";
              defaultText = literalExpression ''"''${config.services.tangled-knot.stateDir}/sealed-keys"'';
              description = ''
                Sealed store for the knot signing key.
                The knot creates one on first start when the file is absent.
              '';
            };

            master_key_env = mkOption {
              type = types.strMatching "^[A-Z_][A-Z0-9_]*$";
              default = "KNOT_MASTER_KEY";
              description = ''
                Name of the environment variable holding the base64 master key that unseals
                {option}`services.tangled-knot.settings.secrets.sealed_key_file`.
                Set the value itself in {option}`services.tangled-knot.environmentFile`.
              '';
            };
          };

          atproto.plc_directory = mkOption {
            type = types.str;
            default = "https://plc.directory";
            description = "AT Protocol PLC directory.";
          };

          contact.email = mkOption {
            type = types.str;
            example = "admin@knot.example.com";
            description = "Operator contact email, served by `org.tangled.knot.describeKnot`.";
          };

          xrpc.trusted_proxy_header = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "x-forwarded-for";
            description = ''
              Header a trusted reverse proxy appends the client address to.
              While this is null, rate limiting keys every request on the proxy's own address.
              Only set it if a trusted proxy overwrites the header, since a client can forge it otherwise.
            '';
          };

          lfs.store_path = mkOption {
            type = types.path;
            default = "${cfg.stateDir}/lfs";
            defaultText = literalExpression ''"''${config.services.tangled-knot.stateDir}/lfs"'';
            description = "Directory for the Git LFS and blob store.";
          };

          tls = {
            cert_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              example = "/var/lib/acme/knot.example.com/fullchain.pem";
              description = ''
                Certificate chain the knot presents.
                The knot serves plain HTTP while this and
                {option}`services.tangled-knot.settings.tls.acme_enabled` are both unset,
                which suits a reverse proxy in front.
              '';
            };

            key_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              example = "/var/lib/acme/knot.example.com/key.pem";
              description = ''
                Private key for {option}`services.tangled-knot.settings.tls.cert_path`.
                Set both or neither.
              '';
            };

            http3 = mkOption {
              type = types.bool;
              default = true;
              description = ''
                Whether to serve HTTP/3 over QUIC on the UDP port matching
                {option}`services.tangled-knot.settings.server.listen_addr`.
              '';
            };

            acme_enabled = mkOption {
              type = types.bool;
              default = false;
              description = ''
                Whether the knot obtains certificates over ACME (TLS-ALPN-01) itself instead of reading
                {option}`services.tangled-knot.settings.tls.cert_path`.
              '';
            };

            acme_cache_dir = mkOption {
              type = types.path;
              default = "${cfg.stateDir}/acme";
              defaultText = literalExpression ''"''${config.services.tangled-knot.stateDir}/acme"'';
              description = "Directory for the ACME account key and issued certificates.";
            };

            acme_contact = mkOption {
              type = types.nullOr types.str;
              default = null;
              example = "admin@knot.example.com";
              description = "Contact email the knot registers the ACME account with, required when ACME is enabled.";
            };

            acme_staging = mkOption {
              type = types.bool;
              default = false;
              description = "Whether to use the Let's Encrypt staging directory.";
            };

            mtls_enabled = mkOption {
              type = types.bool;
              default = false;
              description = ''
                Whether to serve the mTLS admin surface on
                {option}`services.tangled-knot.settings.server.internal_listen_addr`.
              '';
            };

            mtls_client_ca_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = "CA that signs admin client certificates, required when mTLS is enabled.";
            };

            mtls_admin_spki_pin = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Base64 SHA-256 SPKI pin of the admin client certificate, required when mTLS is enabled.";
            };
          };
        };
      };

      description = ''
        Configuration rendered to `/etc/knot/config.toml`.
        Keys beyond the ones declared here are passed through unchanged, and
        `knot-server validate --config-only` checks the result at build time.
        Run `knot-server config-template` for the full list of keys.
        Put secrets in {option}`services.tangled-knot.environmentFile`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !config.services.openssh.enable || !(lib.elem sshPort config.services.openssh.ports);
        message = "services.tangled-knot.settings.server.ssh_listen_addr uses port ${toString sshPort}, which services.openssh already listens on.";
      }
      {
        assertion = (tls.cert_path == null) == (tls.key_path == null);
        message = "services.tangled-knot.settings.tls.cert_path and tls.key_path must both be set or both unset.";
      }
      {
        assertion = !(tls.acme_enabled && tls.cert_path != null);
        message = "services.tangled-knot.settings.tls.acme_enabled can't be combined with a static tls.cert_path.";
      }
      {
        assertion = !tls.acme_enabled || tls.acme_contact != null;
        message = "services.tangled-knot.settings.tls.acme_contact is required when tls.acme_enabled is set.";
      }
      {
        assertion = !tls.acme_enabled || !isLoopback server.listen_addr;
        message = "services.tangled-knot.settings.tls.acme_enabled needs settings.server.listen_addr to be reachable, but ${server.listen_addr} is loopback.";
      }
      {
        assertion = !tls.mtls_enabled || tlsEnabled;
        message = "services.tangled-knot.settings.tls.mtls_enabled requires a certificate from tls.cert_path or ACME.";
      }
      {
        assertion =
          !tls.mtls_enabled || (tls.mtls_client_ca_path != null && tls.mtls_admin_spki_pin != null);
        message = "services.tangled-knot.settings.tls.mtls_enabled requires tls.mtls_client_ca_path and tls.mtls_admin_spki_pin.";
      }
    ];

    warnings =
      lib.optional (tls.acme_enabled && listenPort != 443)
        "services.tangled-knot validates certificates over TLS-ALPN-01, which a certificate authority reaches on TCP port 443, but settings.server.listen_addr uses port ${toString listenPort}. Make sure port 443 is forwarded to it.";

    environment.systemPackages = [ cfg.package ];

    environment.etc."knot/config.toml".source = configFile;

    users.users = lib.mkIf (cfg.user == "knot") {
      knot = {
        isSystemUser = true;
        home = cfg.stateDir;
        inherit (cfg) group;
      };
    };

    users.groups = lib.mkIf (cfg.group == "knot") { knot = { }; };

    systemd.tmpfiles.settings."10-tangled-knot" = lib.genAttrs stateDirs (path: {
      d = {
        mode = if path == tls.acme_cache_dir then "0700" else "0750";
        inherit (cfg) user group;
      };
    });

    systemd.services.tangled-knot = {
      description = "Tangled knot git server";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      restartTriggers = [ configFile ];

      startLimitIntervalSec = 60;
      startLimitBurst = 5;

      serviceConfig = {
        User = cfg.user;
        Group = cfg.group;
        UMask = "0077";
        WorkingDirectory = cfg.stateDir;
        EnvironmentFile = cfg.environmentFile;
        ExecStart = "${lib.getExe cfg.package} --config /etc/knot/config.toml";
        Restart = "on-failure";
        RestartSec = 5;
        TimeoutStopSec = 120;
        LimitNOFILE = 65536;
        AmbientCapabilities = lib.optional bindsPrivilegedPort "CAP_NET_BIND_SERVICE";
        CapabilityBoundingSet = lib.optional bindsPrivilegedPort "CAP_NET_BIND_SERVICE";
        ReadWritePaths = stateDirs ++ map (dir: "-${dir}") keyDirs;
        NoNewPrivileges = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        ProtectHome = !usesHomePath;
        PrivateTmp = true;
        PrivateDevices = true;
        PrivateUsers = !bindsPrivilegedPort;
        ProtectHostname = true;
        ProtectClock = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        RemoveIPC = true;
        PrivateMounts = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        SystemCallArchitectures = "native";
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = publicTcpPorts;
      allowedUDPPorts = publicUdpPorts;
    };
  };

  meta.maintainers = with lib.maintainers; [ esteve ];
}
