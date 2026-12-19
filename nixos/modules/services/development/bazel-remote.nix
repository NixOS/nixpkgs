{
  config,
  lib,
  pkgs,
  ...
}:

# Test: ../../../../nixos/tests/bazel-remote.nix
let
  cfg = config.services.bazel-remote;
in
{
  options.services.bazel-remote = {
    enable = lib.mkEnableOption "bazel-remote, a remote cache for Bazel";

    package = lib.mkPackageOption pkgs "bazel-remote" { };

    user = lib.mkOption {
      type = lib.types.str;
      default = "bazel-remote";
      description = "User account under which bazel-remote runs.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "bazel-remote";
      description = "Group under which bazel-remote runs.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Opens port in firewall for bazel-remote's http and gprc ports (TCP-only)";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/cache/bazel-remote";
      description = "Directory where bazel-remote stores its cache.";
    };

    fileHandleLimit = lib.mkOption {
      type = lib.types.ints.positive;
      default = 40000;
      description = "Maximum number of file handles the service can operate.";
    };

    maxSize = lib.mkOption {
      type = lib.types.ints.positive;
      default = 20;
      description = "Maximum cache size in GiB.";
    };

    httpAddress = lib.mkOption {
      type = lib.types.str;
      default = "0.0.0.0";
      description = "HTTP listen address.";
    };
    httpPort = lib.mkOption {
      type = lib.types.port;
      default = 8080;
      description = "HTTP listen port.";
    };

    grpcAddress = lib.mkOption {
      type = lib.types.str;
      default = "0.0.0.0";
      description = "gRPC listen address (Buck2/Bazel connect here).";
    };
    grpcPort = lib.mkOption {
      type = lib.types.port;
      default = 9092;
      description = "gRPC listen port (Buck2/Bazel connect here).";
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = lib.literalExpression ''
        [
          "--zstd_implementation=cgo"
          "--enable_endpoint_metrics"
          "--s3.endpoint=storage.example.com"
          "--s3.bucket=builds"
        ]
      '';
      description = "Extra command-line arguments passed to bazel-remote.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${cfg.user} = {
      isSystemUser = true;
      group = cfg.group;
      home = cfg.dataDir;
      createHome = true;
    };

    users.groups.${cfg.group} = { };

    systemd.services.bazel-remote = {
      description = "bazel-remote cache";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        User = cfg.user;
        Group = cfg.group;
        ExecStart = lib.concatStringsSep " " (
          [
            "${cfg.package}/bin/bazel-remote"
            "--dir ${cfg.dataDir}"
            "--max_size ${toString cfg.maxSize}"
            "--http_address ${cfg.httpAddress}:${toString cfg.httpPort}"
            "--grpc_address ${cfg.grpcAddress}:${toString cfg.grpcPort}"
          ]
          ++ cfg.extraArgs
        );
        Restart = "on-failure";
        LimitNOFILE = cfg.fileHandleLimit;
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [
        cfg.httpPort
        cfg.grpcPort
      ];
    };
  };
}
