{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.monero;

  listToConf = option: list: lib.concatMapStrings (value: "${option}=${value}\n") list;

  login = (cfg.rpc.user != null && cfg.rpc.password != null);

  # Everything monerod ever writes - the generated config, the chain and, since
  # the generated config pins `log-file=/dev/stdout`, its logs too - lives under
  # `dataDir`, so that single path decides both what the sandbox has to keep
  # writable and which protections would hide the daemon's own files.
  dataDirInVarLib = lib.strings.hasPrefix "/var/lib/" cfg.dataDir;

  # `ProtectHome=` hides /home, /root and /run/user from the service. A data
  # directory below one of those (the option is free-form and even becomes the
  # daemon's home directory) would be hidden along with the chain, so this one
  # protection has to follow where `dataDir` points instead of being fixed.
  protectedHomePaths = [
    "/home"
    "/root"
    "/run/user"
  ];
  dataDirInHome = lib.any (path: lib.strings.hasPrefix "${path}/" cfg.dataDir) protectedHomePaths;

  configFile =
    with cfg;
    pkgs.writeText "monero.conf" ''
      log-file=/dev/stdout
      data-dir=${dataDir}

      ${lib.optionalString mining.enable ''
        start-mining=${mining.address}
        mining-threads=${toString mining.threads}
      ''}

      rpc-bind-ip=${rpc.address}
      rpc-bind-port=${toString rpc.port}
      ${lib.optionalString login ''
        rpc-login=${rpc.user}:${rpc.password}
      ''}
      ${lib.optionalString rpc.restricted ''
        restricted-rpc=1
      ''}

      ${lib.optionalString (banlist != null) ''
        ban-list=${banlist}
      ''}

      limit-rate-up=${toString limits.upload}
      limit-rate-down=${toString limits.download}
      max-concurrency=${toString limits.threads}
      block-sync-size=${toString limits.syncSize}

      ${listToConf "add-peer" extraNodes}
      ${listToConf "add-priority-node" priorityNodes}
      ${listToConf "add-exclusive-node" exclusiveNodes}

      ${lib.optionalString prune ''
        prune-blockchain=1
        sync-pruned-blocks=1
      ''}

      ${extraConfig}
    '';

in

{

  ###### interface

  options = {

    services.monero = {

      enable = lib.mkEnableOption "Monero node daemon";

      dataDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/monero";
        description = ''
          The directory where Monero stores its data files.

          This is the only location the daemon writes to, so it also decides how far
          the service can be sandboxed: below `/home`, `/root` or `/run/user` it would
          be hidden by `ProtectHome=`, which is therefore turned off for such a
          directory.
        '';
      };

      banlist = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = ''
          Path to a text file containing IPs to block.
          Useful to prevent DDoS/deanonymization attacks.

          <https://github.com/monero-project/meta/issues/1124>
        '';
        example = lib.literalExpression ''
          builtins.fetchurl {
            url = "https://raw.githubusercontent.com/rblaine95/monero-banlist/c6eb9413ddc777e7072d822f49923df0b2a94d88/block.txt";
            hash = "";
          };
        '';
      };

      mining.enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to mine monero.
        '';
      };

      mining.address = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = ''
          Monero address where to send mining rewards.
        '';
      };

      mining.threads = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 0;
        description = ''
          Number of threads used for mining.
          Set to `0` to use all available.
        '';
      };

      rpc.user = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          User name for RPC connections.
        '';
      };

      rpc.password = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Password for RPC connections.

          ::: {.warning}
          A literal value is written to `monero.conf` in the Nix store, which is
          world-readable. To keep the password out of the store, set this to a
          placeholder such as `"$MONERO_RPC_PASSWORD"` and provide the value
          through {option}`services.monero.environmentFile`.
          :::
        '';
      };

      rpc.address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = ''
          IP address the RPC server will bind to.
        '';
      };

      rpc.port = lib.mkOption {
        type = lib.types.port;
        default = 18081;
        description = ''
          Port the RPC server will bind to.
        '';
      };

      rpc.restricted = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to restrict RPC to view only commands.
        '';
      };

      limits.upload = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= -1);
        default = -1;
        description = ''
          Limit of the upload rate in kB/s.
          Set to `-1` to leave unlimited.
        '';
      };

      limits.download = lib.mkOption {
        type = lib.types.addCheck lib.types.int (x: x >= -1);
        default = -1;
        description = ''
          Limit of the download rate in kB/s.
          Set to `-1` to leave unlimited.
        '';
      };

      limits.threads = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 0;
        description = ''
          Maximum number of threads used for a parallel job.
          Set to `0` to leave unlimited.
        '';
      };

      limits.syncSize = lib.mkOption {
        type = lib.types.ints.unsigned;
        default = 0;
        description = ''
          Maximum number of blocks to sync at once.
          Set to `0` for adaptive.
        '';
      };

      extraNodes = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          List of additional peer IP addresses to add to the local list.
        '';
      };

      priorityNodes = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          List of peer IP addresses to connect to and
          attempt to keep the connection open.
        '';
      };

      exclusiveNodes = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          List of peer IP addresses to connect to *only*.
          If given the other peer options will be ignored.
        '';
      };

      prune = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to prune the blockchain.
          <https://www.getmonero.org/resources/moneropedia/pruning.html>
        '';
      };

      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = "/var/lib/monero/monerod.env";
        description = ''
          Path to an EnvironmentFile for the monero service as defined in {manpage}`systemd.exec(5)`.

          Secrets may be passed to the service by specifying placeholder variables in the Nix config
          and setting values in the environment file.

          Example:

          ```
          # In environment file:
          MINING_ADDRESS=888tNkZrPN6JsEgekjMnABU4TBzc2Dt29EPAvkRxbANsAnjyPbb3iQ1YBRk1UXcdRsiKc9dhwMVgN5S9cQUiyoogDavup3H
          MONERO_RPC_PASSWORD=correct-horse-battery-staple
          ```

          ```
          # Service config
          services.monero.mining.address = "$MINING_ADDRESS";
          services.monero.rpc.password = "$MONERO_RPC_PASSWORD";
          ```
        '';
      };

      extraConfig = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = ''
          Extra lines to be added verbatim to monerod configuration.
        '';
      };

      randomxFullMem =
        lib.mkEnableOption (
          lib.mdEscape ''
            the full `RandomX` dataset
          ''
        )
        // {
          description = ''
            Allocate the ~2 GB `RandomX` dataset on top of the 256 MB cache, so that
            verifying proof-of-work takes the fast path. This changes verification
            only - mining allocates the dataset either way - which makes it worth
            having on a node that is catching up or that serves other peers, at the
            cost of keeping that dataset in memory for as long as it runs.

            Without it monerod logs once: "RandomX dataset is not enabled by default.
            Use MONERO_RANDOMX_FULL_MEM environment variable to enable it."
          '';
        };

    };

  };

  ###### implementation

  config = lib.mkIf cfg.enable {

    users.users.monero = {
      isSystemUser = true;
      group = "monero";
      description = "Monero daemon user";
      home = cfg.dataDir;
      createHome = !(lib.strings.hasPrefix "/var/lib/" cfg.dataDir);
    };

    users.groups.monero = { };

    systemd.services.monero = {
      description = "monero daemon";
      after = [ "network.target" ];
      wants = [ "network.target" ];
      requires = [ "monero.socket" ];
      wantedBy = [ "multi-user.target" ];

      preStart = ''
        umask 077
        ${pkgs.envsubst}/bin/envsubst \
          -i ${configFile} \
          -o ${cfg.dataDir}/monerod.conf
      '';

      serviceConfig = {
        User = "monero";
        Group = "monero";
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) [ cfg.environmentFile ];

        # Read by monerod's RandomX glue, where the presence of the variable is what
        # counts: it asks for the full dataset instead of only the cache.
        Environment = lib.optional cfg.randomxFullMem "MONERO_RANDOMX_FULL_MEM=1";

        ExecStart = "${lib.getExe' pkgs.monero-cli "monerod"} --config-file=${cfg.dataDir}/monerod.conf";

        # systemd hands the pipe over as standard input. Reading a descriptor it was
        # given needs no socket of its own, so this does not widen
        # `RestrictAddressFamilies=`.
        StandardInput = "socket";
        StandardOutput = "journal";
        StandardError = "journal";
        Sockets = [ "monero.socket" ];
        Restart = "always";
        SuccessExitStatus = [
          0
          1
        ];
        StateDirectory = lib.mkIf dataDirInVarLib (lib.strings.removePrefix "/var/lib/" cfg.dataDir);
        ReadWritePaths = lib.mkIf (!dataDirInVarLib) [ cfg.dataDir ];
        WorkingDirectory = "${cfg.dataDir}";

        # An empty assignment *clears* the bounding set; leaving the setting out
        # would instead inherit it unchanged from the service manager. Nothing here
        # needs a capability: every port is above 1024, the private /dev has urandom,
        # and monerod never changes credentials or namespaces at runtime.
        CapabilityBoundingSet = lib.mkDefault "";
        LockPersonality = lib.mkDefault true;
        NoNewPrivileges = lib.mkDefault true;
        PrivateDevices = lib.mkDefault true;
        PrivateMounts = lib.mkDefault true;
        # Left off on purpose: this is a public node, so it has to reach its seed
        # nodes and be reachable from the arbitrary addresses its peers come from.
        # Same reason `IPAddressDeny=` stays unset.
        PrivateNetwork = lib.mkDefault false;
        PrivateTmp = lib.mkDefault true;
        PrivateUsers = lib.mkDefault true;
        ProcSubset = lib.mkDefault "pid";
        ProtectClock = lib.mkDefault true;
        # Not simply `true`: that hides /home, /root and /run/user, and a data
        # directory below one of those would take the chain with it.
        ProtectHome = lib.mkDefault (!dataDirInHome);
        ProtectHostname = lib.mkDefault true;
        ProtectSystem = lib.mkDefault "strict";
        ProtectControlGroups = lib.mkDefault true;
        ProtectKernelLogs = lib.mkDefault true;
        ProtectKernelModules = lib.mkDefault true;
        ProtectKernelTunables = lib.mkDefault true;
        ProtectProc = lib.mkDefault "invisible";
        RemoveIPC = lib.mkDefault true;
        RestrictNamespaces = lib.mkDefault true;
        RestrictRealtime = lib.mkDefault true;
        RestrictSUIDSGID = lib.mkDefault true;
        SystemCallArchitectures = lib.mkDefault "native";
        SystemCallFilter = "@system-service";
        UMask = "0077";

        # Every socket monerod opens is an Internet socket: its p2p and RPC listeners,
        # the ZMQ publisher and the SOCKS proxies of the anonymity networks. It also
        # asks `getifaddrs()`, which talks to the kernel over netlink, for the address
        # to announce to peers. Local sockets are not needed: name resolution goes
        # through the `dns` NSS module, which queries the servers named in
        # /etc/resolv.conf itself, and logging writes to a stdout descriptor that
        # systemd hands over already connected.
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
        ];

        # Nothing outside the store may be executed, so a file that somehow reached
        # the writable data directory cannot be run from there. Shared objects count
        # as executable content too - a `noexec` mount also refuses an executable
        # mapping - which is why the store is exempted: the daemon, its libraries and
        # the dynamic loader all live in it.
        NoExecPaths = lib.mkDefault [ "/" ];
        ExecPaths = lib.mkDefault [ builtins.storeDir ];

        # Deliberately *not* set: `MemoryDenyWriteExecute=`. Monerod verifies
        # proof-of-work with RandomX, which JIT-compiles and so needs memory that is
        # writable first and executable afterwards; with that option the daemon fails
        # at startup. The two settings above still keep it from executing any file on
        # disk, and they need no executable mapping of their own.
      };
    };

    systemd.sockets.monero = {
      description = "Monero daemon command pipe";

      socketConfig = {
        SocketUser = config.systemd.services.monero.serviceConfig.User;
        SocketGroup = config.systemd.services.monero.serviceConfig.Group;
        ListenFIFO = "/run/monero/monero.sock";
        RemoveOnStop = true;
        DirectoryMode = "0750";
        SocketMode = "0660";
        # Workaround to: https://github.com/systemd/systemd/issues/4125
        User = config.systemd.services.monero.serviceConfig.User;
        Group = config.systemd.services.monero.serviceConfig.Group;
        ExecStartPre = "/run/current-system/sw/bin/true";
        RuntimeDirectory = "monero";
        RuntimeDirectoryMode = "0750";
      };
    };

    assertions = lib.singleton {
      assertion = cfg.mining.enable -> cfg.mining.address != "";
      message = ''
        You need a Monero address to receive mining rewards:
        specify one using option monero.mining.address.
      '';
    };

  };

  meta.maintainers = with lib.maintainers; [ rnhmjoj ];

}
