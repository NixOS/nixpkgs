# Non-module dependencies (`importApply`)
{ }:

# Service module
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.llama-cpp;
in
{
  # https://nixos.org/manual/nixos/unstable/#modular-services
  _class = "service";

  meta.maintainers = with lib.maintainers; [ randomizedcoder ];

  options.llama-cpp = {
    package = lib.mkOption {
      type = lib.types.package;
      defaultText = lib.literalMD "The package that provided this module.";
      description = "The llama-cpp package to use.";
    };

    settings = lib.mkOption {
      type = lib.types.submodule {
        freeformType = with lib.types; attrsOf anything;

        options = {
          host = lib.mkOption {
            type = lib.types.str;
            default = "127.0.0.1";
            example = "0.0.0.0";
            description = "IP address on which the server should listen.";
          };

          port = lib.mkOption {
            type = lib.types.port;
            default = 8080;
            description = ''
              Port on which the server should listen. Each instance needs its
              own port.
            '';
          };
        };
      };
      default = { };
      example = {
        port = 8081;
        model = "/mnt/llms/model.gguf";
        ctx-size = 32768;
        temp = 0.6;
        flash-attn = "on";
      };
      description = ''
        Command-line arguments for `llama-server`.

        See <https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md>
        for the full list of options.

        ::: {.note}
        To load models on demand, or to choose a GPU for each model, a single
        instance in router mode is usually enough: leave `model` unset and use
        `models-dir` or `models-preset`. Use several instances to give each its
        own package, resource limits, or start and stop control.
        :::
      '';
    };
  };

  config = {
    process.argv = [
      (lib.getExe' cfg.package "llama-server")
    ];

    process.flagFormat = name: {
      option =
        if lib.hasPrefix "-" name then
          name
        else if lib.stringLength name > 1 then
          "--${name}"
        else
          "-${name}";
      sep = null;
      explicitBool = false;
    };

    # A list repeats the flag. Floats are not a valid `process.flags` type.
    process.flags = lib.concatLists (
      lib.mapAttrsToList (
        name: values:
        map (value: { ${name} = if lib.isFloat value then toString value else value; }) (lib.toList values)
      ) cfg.settings
    );
  }
  // lib.optionalAttrs (options ? systemd) {
    # Keep in sync with nixos/modules/services/misc/llama-cpp.nix
    systemd.service = {
      description = "llama.cpp HTTP server";
      after = [ "network.target" ];

      environment.LLAMA_CACHE = "%C/%N";

      serviceConfig = {
        Restart = "on-failure";
        RestartSec = 300;

        # %N is the unit name, so that instances do not share state.
        DynamicUser = true;
        StateDirectory = "%N";
        CacheDirectory = "%N";
        WorkingDirectory = "%S/%N";

        AmbientCapabilities = [ "" ];
        CapabilityBoundingSet = [ "" ];
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = false; # Required for GPU support.
        PrivateMounts = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
      };
    };
  };
}
