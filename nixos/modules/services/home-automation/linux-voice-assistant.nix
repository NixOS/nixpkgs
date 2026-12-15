{
  config,
  lib,
  utils,
  pkgs,
  ...
}:

let
  cfg = config.services.linux-voice-assistant;
  stateDir = "/var/lib/linux-voice-assistant";
  bundledWakeWords = "${cfg.package}/${pkgs.python3.sitePackages}/wakewords/internal";
in
{
  options.services.linux-voice-assistant = {
    enable = lib.mkEnableOption "Linux Voice Assistant, a voice satellite for Home Assistant that speaks the ESPHome protocol";

    package = lib.mkPackageOption pkgs "linux-voice-assistant" { };

    user = lib.mkOption {
      type = lib.types.str;
      default = "linux-voice-assistant";
      description = ''
        User to run Linux Voice Assistant as.
        The user is only created if it keeps its default value.
        It needs access to a PulseAudio-compatible sound server, see [](#module-services-linux-voice-assistant-audio).
      '';
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "linux-voice-assistant";
      description = "Group to run Linux Voice Assistant as.";
    };

    name = lib.mkOption {
      type = lib.types.str;
      default = config.networking.hostName;
      defaultText = lib.literalExpression "config.networking.hostName";
      example = "Kitchen";
      description = "Name of the device in Home Assistant.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 6053;
      description = "Port of the ESPHome API that Home Assistant connects to.";
    };

    audioInputDevice = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "USB";
      description = ''
        Name, or part of the name, of the microphone to use.
        If `null`, the default input of the sound server is used.
        Run `linux-voice-assistant --list-input-devices` as the service user to list the available devices.
      '';
    };

    audioOutputDevice = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "pulse/alsa_output.usb-example.analog-stereo";
      description = ''
        mpv name of the output device for responses and sounds.
        If `null`, the default output of the sound server is used.
        Run `linux-voice-assistant --list-output-devices` as the service user to list the available devices.
      '';
    };

    wakeWords = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            model = lib.mkOption {
              type = lib.types.nullOr lib.types.path;
              default = null;
              example = lib.literalExpression "./computer.tflite";
              description = ''
                The `.tflite` model file of a custom wake word.
                If `null`, the bundled wake word with the same name is used.
              '';
            };

            manifest = lib.mkOption {
              type = lib.types.nullOr lib.types.path;
              default = null;
              example = lib.literalExpression "./computer.json";
              description = ''
                The `.json` manifest of a custom wake word, whose `model` entry is the file name the model is stored as.
                If `null`, the manifest of the bundled wake word with the same name is used.
                Required if `model` is set.
              '';
            };

            engine = lib.mkOption {
              type = lib.types.enum [
                "microwakeword"
                "openwakeword"
              ];
              default = "microwakeword";
              description = "Engine of the wake word.";
            };
          };
        }
      );
      default = { };
      example = lib.literalExpression ''
        {
          hey_jarvis = { };
          computer = {
            model = ./computer.tflite;
            manifest = ./computer.json;
          };
        }
      '';
      description = ''
        The wake words that Home Assistant offers.
        The attribute name is the file name of the manifest without `.json`, for example `okay_nabu`, or `hey_jarvis_v0.1`.
        If empty, all bundled wake words are offered.
        Otherwise only the specified ones are offered, plus the ones that Home Assistant downloads.
        Until a wake word is chosen in Home Assistant, the one from `--wake-model` (default `okay_nabu`) is active, falling back to `okay_nabu` and then to any available one.
        Set another with `extraArgs = [ "--wake-model" "hey_jarvis" ]`.
        Only used if [](#opt-services.linux-voice-assistant.wakeWordRootDir) is not set.
      '';
    };

    wakeWordRootDir = lib.mkOption {
      type = lib.types.path;
      default =
        if cfg.wakeWords == { } then
          pkgs.linkFarm "linux-voice-assistant-wake-words" {
            internal = bundledWakeWords;
            downloaded = "${stateDir}/downloaded";
            custom = "${stateDir}/custom";
          }
        else
          pkgs.runCommand "linux-voice-assistant-wake-words" { nativeBuildInputs = [ pkgs.jq ]; } ''
            mkdir -p $out/{internal,custom}/{microwakeword,openwakeword}
            ln -s ${stateDir}/downloaded $out/downloaded
            ln -s ${bundledWakeWords}/microwakeword/stop.{json,tflite} $out/internal/microwakeword
            ${lib.concatMapAttrsStringSep "\n" (
              id: ww:
              let
                manifest =
                  if ww.manifest != null then ww.manifest else "${bundledWakeWords}/${ww.engine}/${id}.json";
                dir = "$out/${if ww.model != null then "custom" else "internal"}/${ww.engine}";
              in
              ''
                [ -e ${manifest} ] || { echo "services.linux-voice-assistant.wakeWords.${id}: no bundled ${ww.engine} model named ${id}" >&2; exit 1; }
                model=$(jq -r .model ${manifest})
                ln -s ${
                  if ww.model != null then ww.model else "${bundledWakeWords}/${ww.engine}/$model"
                } ${dir}/$model
                ln -s ${manifest} ${dir}/${id}.json
              ''
            ) cfg.wakeWords}
          '';
      example = "/var/lib/linux-voice-assistant/wake-words";
      defaultText = lib.literalMD "the bundled wake words, or the ones from `wakeWords`, plus `downloaded` (and `custom`, if `wakeWords` is empty) from the state directory";
      description = ''
        Root directory of the wake word layout, with the subdirectories `internal`, `downloaded` and `custom`, each containing `microwakeword` and `openwakeword`.
        Overriding it replaces the wake word files that [](#opt-services.linux-voice-assistant.wakeWords) would provide.
        Wake words that Home Assistant offers are downloaded to `downloaded/microwakeword`, which must be writable by the service user.
        The service can only write below `/var/lib/linux-voice-assistant`. Other locations must be added to `systemd.services.linux-voice-assistant.serviceConfig.ReadWritePaths`.
      '';
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Whether to open the firewall for the ESPHome API port and for mDNS (UDP port 5353), which Home Assistant uses to discover the device.
      '';
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "--wake-model"
        "hey_jarvis"
      ];
      description = ''
        Extra arguments to pass to `linux-voice-assistant`.

        See `linux-voice-assistant --help` for the available options.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = lib.mapAttrsToList (id: ww: {
      assertion = ww.model != null -> ww.manifest != null;
      message = "`services.linux-voice-assistant.wakeWords.${id}.manifest` must be set because `model` is.";
    }) cfg.wakeWords;

    users.users = lib.mkIf (cfg.user == "linux-voice-assistant") {
      linux-voice-assistant = {
        isSystemUser = true;
        description = "Linux Voice Assistant daemon user";
        inherit (cfg) group;
      };
    };

    users.groups = lib.mkIf (cfg.group == "linux-voice-assistant") {
      linux-voice-assistant = { };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.port ];
      allowedUDPPorts = [ 5353 ];
    };

    systemd.services.linux-voice-assistant = {
      description = "Linux Voice Assistant";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [
        "network-online.target"
        "sound.target"
      ];
      serviceConfig = {
        ExecStart = utils.escapeSystemdExecArgs (
          [
            (lib.getExe cfg.package)
            "--name"
            cfg.name
            "--port"
            (toString cfg.port)
            "--preferences-file"
            "${stateDir}/preferences.json"
            "--wake-word-root-dir"
            cfg.wakeWordRootDir
          ]
          ++ lib.optionals (cfg.audioInputDevice != null) [
            "--audio-input-device"
            cfg.audioInputDevice
          ]
          ++ lib.optionals (cfg.audioOutputDevice != null) [
            "--audio-output-device"
            cfg.audioOutputDevice
          ]
          ++ cfg.extraArgs
        );
        User = cfg.user;
        Group = cfg.group;
        StateDirectory = [
          "linux-voice-assistant"
          "linux-voice-assistant/downloaded/microwakeword"
          "linux-voice-assistant/downloaded/openwakeword"
          "linux-voice-assistant/custom/microwakeword"
          "linux-voice-assistant/custom/openwakeword"
        ];
        # Exits at startup if no network interface is up yet.
        Restart = "always";
        RestartSec = 5;

        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = false; # Breaks onnxruntime and the TFLite runtime.
        NoNewPrivileges = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "all"; # Native libraries parse `/proc/cpuinfo`.
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = "read-only"; # A per-user sound server socket lives below `/run/user`.
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
        UMask = "0077";
      };
    };
  };

  meta.doc = ./linux-voice-assistant.md;
  meta.maintainers = with lib.maintainers; [ charludo ];
}
