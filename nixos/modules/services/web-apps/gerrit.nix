{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.gerrit;

  # NixOS option type for git-like configs
  gitIniType =
    let
      primitiveType = lib.types.either lib.types.str (lib.types.either lib.types.bool lib.types.int);
      multipleType = lib.types.either primitiveType (lib.types.listOf primitiveType);
      sectionType = lib.types.lazyAttrsOf multipleType;
      supersectionType = lib.types.lazyAttrsOf (lib.types.either multipleType sectionType);
    in
    lib.types.lazyAttrsOf supersectionType;

  gerritConfig = pkgs.writeText "gerrit.conf" (lib.generators.toGitINI cfg.settings);

  replicationConfig = pkgs.writeText "replication.conf" (
    lib.generators.toGitINI cfg.replicationSettings
  );

  # Wrap the gerrit java with all the java options so it can be called
  # like a normal CLI app
  gerrit-cli = pkgs.writeShellScriptBin "gerrit" ''
    set -euo pipefail
    jvmOpts=(
      ${lib.escapeShellArgs cfg.jvmOpts}
      -Xmx${cfg.jvmHeapLimit}
    )
    exec ${cfg.jvmPackage}/bin/java \
      "''${jvmOpts[@]}" \
      -jar ${cfg.package}/webapps/${cfg.package.name}.war \
      "$@"
  '';

  gerrit-plugins =
    pkgs.runCommand "gerrit-plugins"
      {
        buildInputs = [ gerrit-cli ];
      }
      ''
        shopt -s nullglob
        mkdir $out

        for name in ${toString cfg.builtinPlugins}; do
          echo "Installing builtin plugin $name.jar"
          gerrit cat plugins/$name.jar > $out/$name.jar
        done

        for file in ${toString cfg.plugins}; do
          name=$(echo "$file" | cut -d - -f 2-)
          echo "Installing plugin $name"
          ln -sf "$file" $out/$name
        done
      '';
in
{
  options = {
    services.gerrit = {
      enable = lib.mkEnableOption "Gerrit service";

      package = lib.mkPackageOption pkgs "gerrit" { };

      jvmPackage =
        if (lib.versionAtLeast cfg.package.version "3.15.0") then
          lib.mkPackageOption pkgs "jdk25_headless" { }
        else
          lib.mkPackageOption pkgs "jdk21_headless" { };

      jvmOpts = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "-Dflogger.backend_factory=com.google.common.flogger.backend.log4j.Log4jBackendFactory#getInstance"
          "-Dflogger.logging_context=com.google.gerrit.server.logging.LoggingContext#getInstance"
        ];
        description = "A list of JVM options to start gerrit with.";
      };

      jvmHeapLimit = lib.mkOption {
        type = lib.types.str;
        default = "1024m";
        description = ''
          How much memory to allocate to the JVM heap
        '';
      };

      listenAddress = lib.mkOption {
        type = lib.types.str;
        default = "[::]:8080";
        description = ''
          `hostname:port` to listen for HTTP traffic.

          This is bound using the systemd socket activation.
        '';
      };

      settings = lib.mkOption {
        type = gitIniType;
        default = { };
        description = ''
          Gerrit configuration. This will be generated to the
          `etc/gerrit.config` file.
        '';
      };

      replicationSettings = lib.mkOption {
        type = gitIniType;
        default = { };
        description = ''
          Replication configuration. This will be generated to the
          `etc/replication.config` file.
        '';
      };

      plugins = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        description = ''
          List of plugins to add to Gerrit. Each derivation is a jar file
          itself where the name of the derivation is the name of plugin.
        '';
      };

      builtinPlugins = lib.mkOption {
        type = lib.types.listOf (lib.types.enum cfg.package.passthru.plugins);
        default = [ ];
        description = ''
          List of builtins plugins to install. Those are shipped in the
          `gerrit.war` file.
        '';
      };

      serverId = lib.mkOption {
        type = lib.types.str;
        description = ''
          Set a UUID that uniquely identifies the server.

          This can be generated with
          `nix-shell -p util-linux --run uuidgen`.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {

    assertions = [
      {
        assertion = cfg.replicationSettings != { } -> lib.elem "replication" cfg.builtinPlugins;
        message = "Gerrit replicationSettings require enabling the replication plugin";
      }
    ];

    services.gerrit.settings = {
      cache.directory = "/var/cache/gerrit";
      container.heapLimit = cfg.jvmHeapLimit;
      gerrit.basePath = lib.mkDefault "git";
      gerrit.serverId = cfg.serverId;
      httpd.inheritChannel = "true";
      httpd.listenUrl = lib.mkDefault "http://${cfg.listenAddress}";
      index.type = lib.mkDefault "lucene";
    };

    # Add the gerrit CLI to the system to run `gerrit init` and friends.
    environment.systemPackages = [ gerrit-cli ];

    systemd.sockets.gerrit = {
      unitConfig.Description = "Gerrit HTTP socket";
      wantedBy = [ "sockets.target" ];
      listenStreams = [ cfg.listenAddress ];
    };

    systemd.services.gerrit = {
      description = "Gerrit";

      wantedBy = [ "multi-user.target" ];
      requires = [ "gerrit.socket" ];
      after = [
        "gerrit.socket"
        "network.target"
      ];

      path = [
        gerrit-cli
        pkgs.bash
        pkgs.coreutils
        pkgs.git
        pkgs.openssh
      ];

      environment = {
        GERRIT_HOME = "%S/gerrit";
        GERRIT_TMP = "%T";
        HOME = "%S/gerrit";
        XDG_CONFIG_HOME = "%S/gerrit/.config";
      };

      preStart = ''
        set -euo pipefail

        # bootstrap if nothing exists
        if [[ ! -d git ]]; then
          gerrit init --batch --no-auto-start
        fi

        # install gerrit.war for the plugin manager
        rm -rf bin
        mkdir bin
        ln -sfv ${cfg.package}/webapps/${cfg.package.name}.war bin/gerrit.war

        # copy the config, keep it mutable because Gerrit
        ln -sfv ${gerritConfig} etc/gerrit.config
        ln -sfv ${replicationConfig} etc/replication.config

        # install the plugins
        rm -rf plugins
        ln -sv ${gerrit-plugins} plugins
      '';

      serviceConfig = {
        DynamicUser = true;
        ExecStart = "${gerrit-cli}/bin/gerrit daemon --console-log";
        LimitNOFILE = 4096;
        StandardInput = "socket";
        StandardOutput = "journal";
        StateDirectory = "gerrit";
        StateDirectoryMode = "750";
        CacheDirectory = "gerrit";
        CacheDirectoryMode = "750";
        WorkingDirectory = "%S/gerrit";
        AmbientCapabilities = "";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MountAPIVFS = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateMounts = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProtectClock = true;
        ProtectControlGroups = "strict";
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
<<<<<<< HEAD
<<<<<<< HEAD
        UMask = 27;
=======
<<<<<<< HEAD
        UMask = 27;
=======
        UMask = "0027";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        UMask = "0027";
=======
        UMask = 27;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };
    };
  };

  meta.maintainers = with lib.maintainers; [
    edef
    zimbatm
    felixsinger
  ];
  # uses attributes of the linked package
  meta.buildDocsInSandbox = false;
}
