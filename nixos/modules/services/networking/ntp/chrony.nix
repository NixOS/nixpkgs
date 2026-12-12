{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.chrony;
  chronyPkg = cfg.package;

  stateDir = cfg.directory;
  driftFile = "${stateDir}/chrony.drift";
  rtcFile = "${stateDir}/chrony.rtc";

  configFile = pkgs.writeText "chrony.conf" ''
    ${lib.concatMapStringsSep "\n" (
      server:
      (if lib.strings.hasInfix "pool" server then "pool " else "server ")
      + server
      + " "
      + cfg.serverOption
      + lib.optionalString (cfg.enableNTS) " nts"
    ) cfg.servers}

    ${lib.optionalString (
      cfg.initstepslew.enabled && (cfg.servers != [ ])
    ) "initstepslew ${toString cfg.initstepslew.threshold} ${lib.concatStringsSep " " cfg.servers}"}

    ${lib.optionalString cfg.makestep.enable "makestep ${toString cfg.makestep.threshold} ${toString cfg.makestep.limit}"}

    driftfile ${driftFile}
    ${lib.optionalString (cfg.keyFile != null && cfg.keyFile != "") "keyfile ${cfg.keyFile}"}
    ${lib.optionalString (cfg.enableRTCTrimming) "rtcfile ${rtcFile}"}
    ${lib.optionalString (cfg.enableNTS) "ntsdumpdir ${stateDir}"}

    ${lib.optionalString (cfg.enableRTCTrimming) "rtcautotrim ${toString cfg.autotrimThreshold}"}
    ${lib.optionalString (!config.time.hardwareClockInLocalTime) "rtconutc"}

    ${cfg.extraConfig}
  '';

  chronyFlags = [
    "-n"
    "-u"
    "chrony"
    "-f"
    "${configFile}"
  ]
  ++ lib.optional cfg.enableMemoryLocking "-m"
  ++ cfg.extraFlags;

  checkConfigScriptFile = pkgs.writeShellScript "chrony-check-config.sh" ''
    set -eu

    # NB these assume stderr is connected to the journal
    note () {
      local IFS=" "
      printf '<5>%s\n' "$*" >&2
    }
    warn () {
      local IFS=" "
      printf '<4>%s\n' "$*" >&2
    }
    err () {
      local IFS=" "
      printf '<3>%s\n' "$*" >&2
    }
    fatal () {
      err "$@"
      exit 1
    }

    # Very basic validation of the setup.
    # It might be nice to check for appropriate permissions, but this is
    # difficult to do accurately without assuming the existence of a
    # sudo-like program, and chrony already does those checks itself
    config_file="${configFile}"
    state_dir="${stateDir}"
    [[ -f "$config_file" ]] ||
      fatal "chrony config file '$config_file' is missing"
    [[ -d "$state_dir" ]] ||
      fatal "chrony state directory '$state_dir' is missing or not a directory"

    # Check for migration problems related to the removal of the auto-created
    # empty keyfile in 26.11.
    state_dir=$(realpath -- "$state_dir")
    old_keyfile="$state_dir/chrony.keys"
    cfg_keyfile=$(sed -ne 's/^[[:blank:]]*keyfile[[:blank:]]*//p' "$config_file")

    if [[ -z "$cfg_keyfile" ]]; then
      # No explicitly configured keyfile post-migration.

      if [[ -h "$old_keyfile" ]]; then
          warn "Potential breakage due to 26.11 upgrade: shared-key packet authentication"
          warn "is not enabled in the chrony configuration, but $old_keyfile"
          warn "is a symlink.  Did you manually replace the empty file created by the NixOS"
          warn "chrony module with a symlink to a file containing packet authentication"
          warn "keys?  If so, see the release notes for instructions on how to correct your"
          warn "configuration and reactivate packet authentication."
          warn "If you aren't using shared-key packet authentication, $old_keyfile"
          warn "can probably be removed, but check what it points to first."
      elif [[ -s "$old_keyfile" ]]; then
          warn "Potential breakage due to 26.11 upgrade: shared-key packet authentication"
          warn "is not enabled in the chrony configuration, but $old_keyfile"
          warn "exists and is not empty.  Did you manually add packet authentication keys"
          warn "to this file?  If so, see the release notes for instructions on how to"
          warn "correct your configuration and reactivate packet authentication.  If you"
          warn "aren't using shared-key packet authentication, $old_keyfile can probably be"
          warn "removed, but check its contents first."
      elif [[ -f "$old_keyfile" ]]; then
          note "Manual cleanup needed after 26.11 upgrade: shared-key packet authentication"
          note "is not enabled in the chrony configuration, but $old_keyfile"
          note "exists and is empty.  The empty file was probably created by an"
          note "older version of the NixOS chrony module; it should be deleted."
      elif [[ -e "$old_keyfile" ]]; then
          warn "Potential breakage due to 26.11 upgrade: shared-key packet authentication"
          warn "is not enabled in the chrony configuration, but $old_keyfile"
          warn "exists and is not a regular file.  chrony was probably ignoring it before."
          warn "If you aren't using shared-key packet authentication, $old_keyfile"
          warn "can probably be removed, but check what it is first.  If you meant to"
          warn "use shared-key packet authentication, consult the chrony manual for"
          warn "how to configure it correctly."
      fi

    else
      # expand symlinks in the directory part of cfg_keyfile, but not in the
      # name itself
      cfg_keyfile_dir=''${cfg_keyfile%/*}
      cfg_keyfile_base=''${cfg_keyfile##*/}
      cfg_keyfile=$(realpath -m "$cfg_keyfile_dir")/$cfg_keyfile_base

      if ! [[ $(realpath --relative-base="$state_dir" -- "$cfg_keyfile") =~ ^/ ]]; then
        warn "Insecure configuration detected: NTP packet authentication keys are"
        warn "symmetric keys that must be kept secret.  They should not be stored in"
        warn "the chrony state directory, or any other directory that is writable by"
        warn "the chrony user.  Relocate $cfg_keyfile to a location suitable"
        warn "for storing secrets.  Make sure it is writable only by root, and readable only"
        warn "by root and the chrony group.  Then update the NixOS configuration option"
        warn "\`services.chrony.keyFile\` to refer to it in its new location."
        warn "If you did not intend to use shared-key NTP packet authentication, remove"
        warn "the option \`services.chrony.keyFile\` from your NixOS configuration."
        warn "$cfg_keyfile should probably also be removed, but check its contents first."
      elif [[ ! -s "$cfg_keyfile" ]]; then
        note "Packet authentication key file '$cfg_keyfile' is empty, missing,"
        note "or not a regular file.  Shared-key NTP packet authentication will not be active."
        note "If you did not intend to use shared-key NTP packet authentication,"
        note "remove the file and remove the option \`services.chrony.keyFile\`"
        note "from your NixOS configuration.  Otherwise, consult the chrony manual and"
        note "the administrators of your NTP servers to learn what to put in this file."
      fi
    fi
  '';

  dispatcherScriptFile = pkgs.callPackage (
    {
      runCommand,
      srcOnly,
    }:
    runCommand "10-chrony-onoffline" { } ''
      cp ${srcOnly chronyPkg}/examples/chrony.nm-dispatcher.onoffline $out
      substituteInPlace $out \
        --replace-fail '/usr/bin/chronyc' '${chronyPkg}/bin/chronyc'
      chmod +x $out
      patchShebangs $out
    ''
  ) { };
in
{
  options = {
    services.chrony = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to synchronise your machine's time using chrony.
          Make sure you disable NTP if you enable this service.
        '';
      };

      package = lib.mkPackageOption pkgs "chrony" { };

      servers = lib.mkOption {
        default = config.networking.timeServers;
        defaultText = lib.literalExpression "config.networking.timeServers";
        type = lib.types.listOf lib.types.str;
        description = ''
          The set of NTP servers from which to synchronise.
        '';
      };

      serverOption = lib.mkOption {
        default = "iburst";
        type = lib.types.enum [
          "iburst"
          "offline"
        ];
        description = ''
          Set option for server directives.

          Use "iburst" to rapidly poll on startup. Recommended if your machine
          is consistently online.

          Use "offline" to prevent polling on startup. Recommended if your
          machine boots offline or is otherwise frequently offline.
        '';
      };

      enableMemoryLocking = lib.mkOption {
        type = lib.types.bool;
        default =
          config.environment.memoryAllocator.provider != "graphene-hardened"
          && config.environment.memoryAllocator.provider != "graphene-hardened-light";
        defaultText = lib.literalExpression ''config.environment.memoryAllocator.provider != "graphene-hardened" && config.environment.memoryAllocator.provider != "graphene-hardened-light"'';
        description = ''
          Whether to add the `-m` flag to lock memory.
        '';
      };

      enableRTCTrimming = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Enable tracking of the RTC offset to the system clock and automatic trimming.
          See also [](#opt-services.chrony.autotrimThreshold)

          ::: {.note}
          This is not compatible with the `rtcsync` directive, which naively syncs the RTC time every 11 minutes.

          Tracking the RTC drift will allow more precise timekeeping,
          especially on intermittently running devices, where the RTC is very relevant.
          :::
        '';
      };

      autotrimThreshold = lib.mkOption {
        type = lib.types.ints.positive;
        default = 30;
        example = 10;
        description = ''
          Maximum estimated error threshold for the `rtcautotrim` command.
          When reached, the RTC will be trimmed.
          Only used when [](#opt-services.chrony.enableRTCTrimming) is enabled.
        '';
      };

      enableNTS = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to enable Network Time Security authentication.
          Make sure it is supported by your selected NTP server(s).
        '';
      };

      keyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          Absolute pathname of a file containing NTP packet authentication keys.

          Because these keys are shared secrets, chronyd requires this file to be owned by
          root (*not* the chrony user), writable only by root, and readable only by root
          and the chrony group.  Also, it should *not* be stored within chrony's state
          directory ([](#opt-services.chrony.directory)), because the chrony user can
          clobber any file in this directory, regardless of ownership.

          ::: {.note}
          Packet authentication keys have to be shared with all configured NTP servers.
          If you're not running your own private NTP pool, you probably want the
          [](#opt-services.chrony.enableNTS) option instead.
          :::
        '';
      };

      initstepslew = {
        enabled = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            DEPRECATED. Consider using `services.chrony.makestep` instead.
            Allow chronyd to make a rapid measurement of the system clock error
            at boot time, and to correct the system clock by stepping before
            normal operation begins.
          '';
        };

        threshold = lib.mkOption {
          type = lib.types.either lib.types.float lib.types.int;
          default = 1000; # by default, same threshold as 'ntpd -g' (1000s)
          description = ''
            The threshold of system clock error (in seconds) above which the
            clock will be stepped. If the correction required is less than the
            threshold, a slew is used instead.
          '';
        };
      };

      makestep = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Allow chronyd to step the system clock if the error is larger than
            the specified threshold.
          '';
        };

        threshold = lib.mkOption {
          type = lib.types.either lib.types.float lib.types.int;
          default = 0.1;
          description = ''
            The threshold of system clock error (in seconds) above which the
            clock will be stepped. If the correction required is less than the
            threshold, a slew is used instead.
          '';
        };

        limit = lib.mkOption {
          type = lib.types.int;
          default = 3;
          description = ''
            The maximum number of times the system clock will be stepped.
            A negative value disables the limit.
          '';
        };
      };

      directory = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/chrony";
        description = "Directory where chrony state is stored.";
      };

      dispatcherScript = lib.mkOption {
        type = lib.types.bool;
        default = config.networking.networkmanager.enable;
        defaultText = lib.literalExpression "config.networking.networkmanager.enable";
        description = ''
          Whether to install the chrony NetworkManager dispatcher script
          to handle connectivity changes.
        '';
      };

      extraConfig = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = ''
          Extra configuration directives that should be added to
          {file}`chrony.conf`
        '';
      };

      extraFlags = lib.mkOption {
        default = [ ];
        example = [ "-s" ];
        type = lib.types.listOf lib.types.str;
        description = "Extra flags passed to the chronyd command.";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [
    thoughtpolice
    vifino
  ];

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ chronyPkg ];

    users.groups.chrony.gid = config.ids.gids.chrony;

    users.users.chrony = {
      uid = config.ids.uids.chrony;
      group = "chrony";
      description = "chrony daemon user";
      home = stateDir;
    };

    networking.networkmanager.dispatcherScripts = lib.mkIf cfg.dispatcherScript [
      {
        type = "basic";
        source = dispatcherScriptFile;
      }
    ];

    services.timesyncd.enable = lib.mkForce false;

    systemd.services.systemd-timedated.environment = {
      SYSTEMD_TIMEDATED_NTP_SERVICES = "chronyd.service";
    };

    systemd.tmpfiles.rules = [
      "d ${stateDir} 0750 chrony chrony - -"
      "f ${driftFile} 0640 chrony chrony - -"
    ]
    ++ lib.optionals cfg.enableRTCTrimming [
      "f ${rtcFile} 0640 chrony chrony - -"
    ];

    systemd.services.chronyd = {
      description = "chrony NTP daemon";

      wantedBy = [ "multi-user.target" ];
      wants = [ "time-sync.target" ];
      before = [ "time-sync.target" ];
      after = [
        "network.target"
        "nss-lookup.target"
      ];
      conflicts = [
        "ntpd.service"
        "systemd-timesyncd.service"
      ];

      path = [ chronyPkg ];

      unitConfig = lib.mkIf (!lib.elem "-x" cfg.extraFlags && !cfg.enableRTCTrimming) {
        ConditionCapability = "CAP_SYS_TIME";
      };
      serviceConfig = {
        Type = "notify";
        ExecStart = "${chronyPkg}/bin/chronyd ${toString chronyFlags}";
        ExecStartPre = checkConfigScriptFile;
        Restart = "on-failure";

        # Proc filesystem
        ProcSubset = "pid";
        ProtectProc = "invisible";
        # Access write directories
        ReadWritePaths = [ "${stateDir}" ];
        UMask = "0027";
        # Capabilities
        CapabilityBoundingSet = [
          "CAP_CHOWN"
          "CAP_DAC_OVERRIDE"
          "CAP_NET_BIND_SERVICE"
          "CAP_SETGID"
          "CAP_SETUID"
          "CAP_SYS_RESOURCE"
          "CAP_SYS_TIME"
        ];
        # Device Access
        DeviceAllow = [
          "char-pps rw"
          "char-ptp rw"
          "char-rtc rw"
        ];
        DevicePolicy = "closed";
        # Security
        NoNewPrivileges = true;
        # Sandboxing
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = false;
        PrivateUsers = false;
        ProtectHostname = true;
        ProtectClock = false;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        RemoveIPC = true;
        PrivateMounts = true;
        # System Call Filtering
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "~@cpu-emulation @debug @keyring @mount @obsolete @privileged @resources"
          "@clock"
          "@setuid"
          "capset"
          "@chown"
        ];
      };
    };

    assertions = [
      {
        assertion =
          !(
            cfg.enableRTCTrimming
            && builtins.any (line: (builtins.match "^ *rtcsync" line) != null) (
              lib.strings.splitString "\n" cfg.extraConfig
            )
          );
        message = ''
          The chrony module now configures `rtcfile` and `rtcautotrim` for you.
          These options conflict with `rtcsync` and cause chrony to crash.
          Unless you are very sure the former isn't what you want, please remove
          `rtcsync` from `services.chrony.extraConfig`.
          Alternatively, disable this behaviour by `services.chrony.enableRTCTrimming = false;`
        '';
      }
      {
        # TODO it can't be inside a *subdirectory* of stateDir either;
        # the check-config script catches that, but this assertion should too.
        assertion =
          cfg.keyFile == null || cfg.keyFile == "" || (lib.filesystem.dirOf cfg.keyFile) != cfg.stateDir;
        message = ''
          The shared-key packet authentication file (`keyFile`) should not be
          stored inside chrony's state directory (`stateDir`), as this makes it
          possible for a process running as the chrony user to replace the file.
          It should be provided by a secrets service, or else kept in a location
          where only root can alter it.
        '';
      }
    ];
  };
}
