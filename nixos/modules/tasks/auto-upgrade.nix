{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.system.autoUpgrade;

in
{

  options = {

    system.autoUpgrade = {

      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to periodically upgrade NixOS to the latest
          version. If enabled, a systemd timer will run
          `nixos-rebuild switch --upgrade` once a
          day.
        '';
      };

      operation = lib.mkOption {
        type = lib.types.enum [
          "switch"
          "boot"
        ];
        default = "switch";
        example = "boot";
        description = ''
          Whether to run
          `nixos-rebuild switch --upgrade` or run
          `nixos-rebuild boot --upgrade`
        '';
      };

      flake = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "github:kloenk/nix";
        description = ''
          The Flake URI of the NixOS configuration to build.
          Disables the option {option}`system.autoUpgrade.channel`.
        '';
      };

      channel = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "https://channels.nixos.org/nixos-14.12-small";
        description = ''
          The URI of the NixOS channel to use for automatic
          upgrades. By default, this is the channel set using
          {command}`nix-channel` (run `nix-channel --list`
          to see the current value).
        '';
      };

      upgrade = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Disable adding the `--upgrade` parameter when `channel`
          is not set, such as when upgrading to the latest version
          of a flake honouring its lockfile.
        '';
      };

      flags = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "-I"
          "stuff=/home/alice/nixos-stuff"
          "--option"
          "extra-binary-caches"
          "http://my-cache.example.org/"
        ];
        description = ''
          Any additional flags passed to {command}`nixos-rebuild`.

          If you are using flakes and use a local repo you can add
          {command}`[ "--update-input" "nixpkgs" "--commit-lock-file" ]`
          to update nixpkgs.
        '';
      };

      dates = lib.mkOption {
        type = lib.types.str;
        default = "04:40";
        example = "daily";
        description = ''
          How often or when upgrade occurs. For most desktop and server systems
          a sufficient upgrade frequency is once a day.

          The format is described in
          {manpage}`systemd.time(7)`.
        '';
      };

      allowReboot = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = ''
          Reboot the system into the new generation instead of a switch
          if the new generation uses a different kernel, kernel modules
          or initrd than the booted system.
          See {option}`rebootWindow` for configuring the times at which a reboot is allowed.
        '';
      };

      randomizedDelaySec = lib.mkOption {
        default = "0";
        type = lib.types.str;
        example = "45min";
        description = ''
          Add a randomized delay before each automatic upgrade.
          The delay will be chosen between zero and this value.
          This value must be a time span in the format specified by
          {manpage}`systemd.time(7)`
        '';
      };

      fixedRandomDelay = lib.mkOption {
        default = false;
        type = lib.types.bool;
        example = true;
        description = ''
          Make the randomized delay consistent between runs.
          This reduces the jitter between automatic upgrades.
          See {option}`randomizedDelaySec` for configuring the randomized delay.
        '';
      };

      rebootWindow = lib.mkOption {
        description = ''
          Define a lower and upper time value (in HH:MM format) which
          constitute a time window during which reboots are allowed
          immediately after the upgrade finishes.

          This option only has an effect when {option}`allowReboot` is enabled.
          The default value of `null` means that reboots are allowed at any time.

          If the system should be rebooted but the time window is missed,
          no reboot will be scheduled, and no switch will be performed.
          The reboot will be reattempted after the next upgrade operation,
          even when no further system upgrades are available,
          as long as the time window is then met.
          Therefore {option}`dates` (with and without {option}`randomizedDelaySec`)
          should be enclosed by the time window.
        '';
        default = null;
        example = {
          lower = "01:00";
          upper = "05:00";
        };
        type =
          with lib.types;
          nullOr (submodule {
            options = {
              lower = lib.mkOption {
                description = "Lower limit of the reboot window";
                type = lib.types.strMatching "[[:digit:]]{2}:[[:digit:]]{2}";
                example = "01:00";
              };

              upper = lib.mkOption {
                description = "Upper limit of the reboot window";
                type = lib.types.strMatching "[[:digit:]]{2}:[[:digit:]]{2}";
                example = "05:00";
              };
            };
          });
      };

      persistent = lib.mkOption {
        default = true;
        type = lib.types.bool;
        example = false;
        description = ''
          Takes a boolean argument. If true, the time when the service
          unit was last triggered is stored on disk. When the timer is
          activated, the service unit is triggered immediately if it
          would have been triggered at least once during the time when
          the timer was inactive. Such triggering is nonetheless
          subject to the delay imposed by RandomizedDelaySec=. This is
          useful to catch up on missed runs of the service when the
          system was powered down.
        '';
      };

      runGarbageCollection = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to automatically run `nix-gc.service` after a successful
          system upgrade.
        '';
      };

      rollback = lib.mkOption {
        default = { };
        description = ''
          Configuration for automatic rollback of failed upgrades.
        '';
        type = lib.types.submodule {
          options = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = ''
                Whether to enable automatic rollback of failed live upgrades.

                When {option}`system.autoUpgrade.allowReboot` is enabled and a
                kernel, initrd or kernel-modules change requires a reboot, the
                upgrade commits the boot profile and reboots without running
                the live-switch {option}`system.autoUpgrade.rollback.healthCheck`
                or live-switch rollback.
              '';
            };

            timeout = lib.mkOption {
              type = lib.types.str;
              default = "60s";
              example = "5min";
              description = ''
                Time span to wait for live-switch activation and
                {option}`system.autoUpgrade.rollback.healthCheck` to succeed
                before automatically rolling back to the previous generation.

                This value must be a time span in the format specified by
                {manpage}`systemd.time(7)`.
              '';
            };

            healthCheck = lib.mkOption {
              type = lib.types.nullOr lib.types.lines;
              default = null;
              example = ''
                systemctl is-system-running --wait
                curl -fsS http://127.0.0.1:8080/healthz
              '';
              description = ''
                Shell script run after activating the new generation to verify
                system health before committing it to the system profile and
                bootloader. Must exit with status 0 before
                {option}`system.autoUpgrade.rollback.timeout` elapses,
                otherwise the upgrade is rolled back to the previous generation.
              '';
            };
          };
        };
      };

    };

  };

  config = lib.mkIf cfg.enable {

    assertions = [
      {
        assertion = !((cfg.channel != null) && (cfg.flake != null));
        message = ''
          The options 'system.autoUpgrade.channel' and 'system.autoUpgrade.flake' cannot both be set.
        '';
      }
      {
        assertion = (cfg.runGarbageCollection -> config.nix.enable);
        message = ''
          The option 'system.autoUpgrade.runGarbageCollection = true' requires 'nix.enable = true'.
        '';
      }
      {
        assertion = (cfg.rollback.enable -> cfg.operation == "switch");
        message = ''
          The option 'system.autoUpgrade.rollback.enable = true' requires 'system.autoUpgrade.operation = "switch"'.
        '';
      }
    ];

    system.autoUpgrade.flags = (
      if cfg.flake == null then
        [ "--no-build-output" ]
        ++ lib.optionals (cfg.channel != null) [
          "-I"
          "nixpkgs=${cfg.channel}/nixexprs.tar.xz"
        ]
      else
        [
          "--refresh"
          "--flake ${cfg.flake}"
        ]
    );

    systemd.services.nixos-upgrade = {
      description = "NixOS Upgrade";

      restartIfChanged = false;
      unitConfig.X-StopOnRemoval = false;
      unitConfig.OnSuccess = lib.optional (
        cfg.runGarbageCollection && config.nix.enable
      ) "nix-gc.service";

      serviceConfig.Type = "oneshot";

      environment =
        config.nix.envVars
        // {
          inherit (config.environment.sessionVariables) NIX_PATH;
          HOME = "/root";
        }
        // config.networking.proxy.envVars;

      path = with pkgs; [
        coreutils
        gnutar
        xz.bin
        gzip
        gitMinimal
        config.nix.package.out
        config.programs.ssh.package
      ];

      script =
        let
          nixos-rebuild = "${config.system.build.nixos-rebuild}/bin/nixos-rebuild";
          date = "${pkgs.coreutils}/bin/date";
          mktemp = "${pkgs.coreutils}/bin/mktemp";
          readlink = "${pkgs.coreutils}/bin/readlink";
          rm = "${pkgs.coreutils}/bin/rm";
          sleep = "${pkgs.coreutils}/bin/sleep";
          nix-env = "${config.nix.package.out}/bin/nix-env";
          shutdown = "${config.systemd.package}/bin/shutdown";
          systemctl = "${config.systemd.package}/bin/systemctl";
          systemd-run = "${config.systemd.package}/bin/systemd-run";
          ln = "${pkgs.coreutils}/bin/ln";
          flock = "${pkgs.util-linux}/bin/flock";
          upgradeFlag = lib.optional (cfg.channel == null && cfg.upgrade) "--upgrade";

          rebootWindowCheck = lib.optionalString (cfg.rebootWindow != null) ''
            current_time="$(${date} +%H:%M)"

            lower="${cfg.rebootWindow.lower}"
            upper="${cfg.rebootWindow.upper}"

            if [[ "''${lower}" < "''${upper}" ]]; then
              if [[ "''${current_time}" > "''${lower}" ]] && \
                 [[ "''${current_time}" < "''${upper}" ]]; then
                do_reboot="true"
              else
                do_reboot="false"
              fi
            else
              # lower > upper, so we are crossing midnight (e.g. lower=23h, upper=6h)
              # we want to reboot if cur > 23h or cur < 6h
              if [[ "''${current_time}" < "''${upper}" ]] || \
                 [[ "''${current_time}" > "''${lower}" ]]; then
                do_reboot="true"
              else
                do_reboot="false"
              fi
            fi
          '';

          # Kernel triple of the booted system, for allowReboot comparison.
          bootedKernelTriple = ''
            booted_kernel="$(${readlink} /run/booted-system/{initrd,kernel,kernel-modules})"
          '';

          # Reboot-window gate shared by both allowReboot paths: sets
          # do_reboot via rebootWindowCheck and exits 0 (skipping the
          # upgrade) when outside the configured window. Callers follow
          # with the reboot itself once the gate passes.
          rebootGate = ''
            ${rebootWindowCheck}
            ${lib.optionalString (cfg.rebootWindow != null) ''
              if [ "''${do_reboot}" != true ]; then
                echo "Outside of configured reboot window, skipping."
                exit 0
              fi
            ''}
          '';

          healthCheckScript = pkgs.writeShellScript "nixos-upgrade-health-check" ''
            set -e
            export PATH="$PATH:/run/current-system/sw/bin"
            ${cfg.rollback.healthCheck}
          '';

          rollbackHelper = pkgs.writeShellScript "nixos-upgrade-rollback" ''
            set -e
            prev="$1"
            state_file="$2"
            tmpdir="$3"
            lock_file="/run/nixos/switch-to-configuration.lock"

            wait_for_activation_lock() {
              attempts=0
              while [ "$attempts" -lt 100 ]; do
                if ${flock} -n "$lock_file" -c true 2>/dev/null; then
                  return 0
                fi
                attempts=$((attempts + 1))
                ${sleep} 0.1
              done
              return 1
            }

            # Symlink creation publishes the entire decision atomically.
            if ! ${ln} -sT rollback "$state_file" 2>/dev/null; then
              [ "$(${readlink} "$state_file")" = rollback ] || exit 0
            fi
            echo "NixOS upgrade rollback timer triggered; reverting to $prev" >&2
            upgrade_main_pid="$4"

            # Signal every process in the upgrade service's cgroup except its
            # main process. The main script is frozen with SIGSTOP first, so
            # it cannot make progress (or contend for the activation lock)
            # while a hung activation is terminated and rolled back. It is
            # terminated only after the rollback has completed, so the
            # upgrade job does not report completion before recovery.
            signal_upgrade_peers() {
              signal_name="$1"
              cgroup_path="$(${systemctl} show -p ControlGroup --value nixos-upgrade.service 2>/dev/null || true)"
              procs_file="/sys/fs/cgroup''${cgroup_path}/cgroup.procs"
              if [ -z "$cgroup_path" ] || [ ! -f "$procs_file" ]; then
                return 1
              fi
              while IFS= read -r pid; do
                [ -n "$pid" ] || continue
                [ "$pid" = "$upgrade_main_pid" ] && continue
                kill -s "$signal_name" "$pid" 2>/dev/null || true
              done < "$procs_file"
            }

            finish_upgrade_service() {
              if [ -n "$upgrade_main_pid" ]; then
                kill -KILL "$upgrade_main_pid" 2>/dev/null || true
              fi
              ${rm} -rf "$tmpdir"
            }

            # Even a failed rollback must release the stopped oneshot.
            if [ "$(${systemctl} show -p MainPID --value nixos-upgrade.service || true)" != "$upgrade_main_pid" ]; then
              upgrade_main_pid=""
            fi
            trap finish_upgrade_service EXIT
            if [ -n "$upgrade_main_pid" ] && kill -STOP "$upgrade_main_pid" 2>/dev/null; then
              signal_upgrade_peers TERM || true
              # A child ignoring TERM can outlive the process holding the lock.
              ${sleep} 0.2
              signal_upgrade_peers KILL || ${systemctl} kill -s SIGKILL nixos-upgrade.service || true
            fi
            if ! wait_for_activation_lock; then
              echo "Cannot revert to $prev: activation lock is still held." >&2
              exit 1
            fi
            "$prev/bin/switch-to-configuration" test
          '';
        in
        if cfg.rollback.enable then
          ''
            prev="$(${readlink} -f /run/current-system)"
            tmpdir="$(${mktemp} -d /run/nixos-upgrade-rollback.XXXXXX)"
            state_file="$tmpdir/state"
            rollback_unit="nixos-upgrade-rollback"
            trap '${rm} -rf "$tmpdir"' EXIT

            # Stream build output to the journal; nixos-rebuild build
            # leaves its result as $tmpdir/result.
            (cd "$tmpdir" && ${nixos-rebuild} build ${toString (cfg.flags ++ upgradeFlag)})
            if [ ! -L "$tmpdir/result" ]; then
              echo "nixos-rebuild build did not produce $tmpdir/result" >&2
              exit 1
            fi
            built="$(${readlink} -f "$tmpdir/result")"

            if [ -z "$built" ] || [ ! -x "$built/bin/switch-to-configuration" ]; then
              echo "Failed to determine built system closure: '$built'" >&2
              exit 1
            fi

            profile=/nix/var/nix/profiles/system
            profile_current="$(${readlink} -f "$profile" 2>/dev/null || true)"

            # A staged boot generation can differ from the live one.
            restore_boot() {
              [ -x "$profile_current/bin/switch-to-configuration" ] &&
                ${nix-env} -p "$profile" --set "$profile_current" &&
                "$profile_current/bin/switch-to-configuration" boot
            }

            ${lib.optionalString cfg.allowReboot ''
              ${bootedKernelTriple}
              built_kernel="$(${readlink} "$built"/{initrd,kernel,kernel-modules})"

              if [ "$booted_kernel" != "$built_kernel" ]; then
                if ! ${nix-env} -p /nix/var/nix/profiles/system --set "$built"; then
                  echo "Failed to update system profile to $built" >&2
                  exit 1
                fi
                if ! "$built/bin/switch-to-configuration" boot; then
                  echo "Failed to install bootloader entries for $built" >&2
                  restore_boot || echo "Failed to restore previous boot configuration" >&2
                  exit 1
                fi
                ${rebootGate}
                ${shutdown} -r +1
                exit 0
              fi
            ''}

            if [ "$built" = "$prev" ]; then
              # The live system already is the target. Never report success
              # while the system profile disagrees with it (e.g. after a
              # previous commit failed after activation): repair the
              # profile and bootloader entries, or fail loudly.
              if [ "$profile_current" != "$built" ]; then
                echo "Live system is $built but system profile is '$profile_current'; repairing profile and bootloader." >&2
                if ! ${nix-env} -p /nix/var/nix/profiles/system --set "$built"; then
                  echo "Failed to repair system profile to $built" >&2
                  exit 1
                fi
                if ! "$built/bin/switch-to-configuration" boot; then
                  echo "Failed to repair bootloader entries for $built" >&2
                  restore_boot || echo "Failed to restore previous boot configuration" >&2
                  exit 1
                fi
              fi
              exit 0
            fi

            rollback_now() {
              if ${ln} -sT rollback "$state_file" 2>/dev/null; then
                # Keep the guard timer armed while attempting recovery: if
                # this rollback hangs or fails, timer expiry lets the
                # transient rollback unit take over (quiesce this service,
                # then revert independently) instead of leaving no fallback.
                if "$prev/bin/switch-to-configuration" test; then
                  ${systemctl} stop "''${rollback_unit}.timer" && ${rm} -rf "$tmpdir" || true
                else
                  echo "Immediate rollback to $prev failed; waiting for the rollback timer to take over." >&2
                  while ${systemctl} is-active --quiet "''${rollback_unit}.timer" || \
                        ${systemctl} is-active --quiet "''${rollback_unit}.service"; do
                    ${sleep} 0.2
                  done
                  if [ "$(${readlink} -f /run/current-system)" != "$prev" ]; then
                    echo "Rollback timer finished without reverting to $prev; retrying once." >&2
                    "$prev/bin/switch-to-configuration" test || true
                  fi
                fi
              else
                while ${systemctl} is-active --quiet "''${rollback_unit}.service"; do
                  ${sleep} 0.2
                done
              fi
            }

            ${systemctl} stop "''${rollback_unit}.timer" "''${rollback_unit}.service" 2>/dev/null || true
            ${systemctl} reset-failed "''${rollback_unit}.timer" "''${rollback_unit}.service" 2>/dev/null || true

            # Transient units live in /run/systemd/transient, so switch-to-configuration's
            # daemon-reload and unit reconciliation never cancel this guard timer.
            ${systemd-run} \
              --on-active=${lib.escapeShellArg cfg.rollback.timeout} \
              --timer-property=AccuracySec=1s \
              --unit="$rollback_unit" \
              --collect \
              --description="Automatic rollback of NixOS upgrade" \
              -- ${rollbackHelper} "$prev" "$state_file" "$tmpdir" "$$"

            # Once armed, the helper needs the claim directory even if
            # this script exits unexpectedly.
            trap - EXIT
            if ! "$built/bin/switch-to-configuration" test; then
              echo "Activation of $built failed; rolling back to $prev" >&2
              rollback_now
              exit 1
            fi

            ${lib.optionalString (cfg.rollback.healthCheck != null) ''
              if ! ${healthCheckScript}; then
                echo "Health check failed for $built; rolling back to $prev" >&2
                rollback_now
                exit 1
              fi
            ''}

            if ${ln} -sT commit "$state_file" 2>/dev/null; then
              ${systemctl} stop "''${rollback_unit}.timer" 2>/dev/null || true
              trap '${rm} -rf "$tmpdir"' EXIT
              commit_failed=""
              if ! ${nix-env} -p /nix/var/nix/profiles/system --set "$built"; then
                echo "Failed to update system profile to $built" >&2
                commit_failed=1
              elif ! "$built/bin/switch-to-configuration" boot; then
                echo "Failed to install bootloader entries for $built" >&2
                commit_failed=1
              fi
              if [ -n "$commit_failed" ]; then
                echo "Commit of $built failed; rolling back to $prev" >&2
                if ! "$prev/bin/switch-to-configuration" test; then
                  echo "Warning: live rollback to $prev failed during commit compensation" >&2
                fi
                restore_boot || echo "Failed to restore previous boot configuration" >&2
                exit 1
              fi
            else
              echo "Rollback timer already triggered before upgrade could commit." >&2
              while ${systemctl} is-active --quiet "''${rollback_unit}.service"; do
                ${sleep} 0.5
              done
              exit 1
            fi
          ''
        else if cfg.allowReboot then
          ''
            ${nixos-rebuild} boot ${toString (cfg.flags ++ upgradeFlag)}
            ${bootedKernelTriple}
            built_kernel="$(${readlink} /nix/var/nix/profiles/system/{initrd,kernel,kernel-modules})"

            if [ "$booted_kernel" = "$built_kernel" ]; then
              ${nixos-rebuild} ${cfg.operation} ${toString cfg.flags}
            else
              ${rebootGate}
              ${shutdown} -r +1
            fi
          ''
        else
          ''
            ${nixos-rebuild} ${cfg.operation} ${toString (cfg.flags ++ upgradeFlag)}
          '';

      startAt = cfg.dates;

      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
    };

    systemd.timers.nixos-upgrade = {
      timerConfig = {
        RandomizedDelaySec = cfg.randomizedDelaySec;
        FixedRandomDelay = cfg.fixedRandomDelay;
        Persistent = cfg.persistent;
      };
    };
  };

}
