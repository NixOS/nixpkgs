{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.system.tmpfiles.seedfiles;
  command = lib.getExe cfg.package;

  mkTmpfilesScript =
    name: flags:
    pkgs.writeShellScript name ''
      set -e
      shopt -s nullglob
      configs=(/etc/tmpfiles.d/*.conf)
      if [ ''${#configs[@]} -eq 0 ]; then
        exit 0
      fi
      # seedfiles cannot read symlinked config files (NixOS links /etc entries
      # through /etc/static), so resolve them first.
      resolved=()
      for f in "''${configs[@]}"; do
        resolved+=("$(realpath "$f" 2>/dev/null || echo "$f")")
      done
      exec ${command} ${flags} "''${resolved[@]}"
    '';

  setupDevEarly = mkTmpfilesScript "seedfiles-setup-dev-early" "--prefix=/dev --create --boot";
  setupDev = mkTmpfilesScript "seedfiles-setup-dev" "--prefix=/dev --create --boot";
  setup = mkTmpfilesScript "seedfiles-setup" "--create --remove --boot --exclude-prefix=/dev";
  clean = mkTmpfilesScript "seedfiles-clean" "--clean";
  resetup = mkTmpfilesScript "seedfiles-resetup" "--create --remove --exclude-prefix=/dev";
  setupSysroot = mkTmpfilesScript "seedfiles-setup-sysroot" "--create --remove --boot --exclude-prefix=/dev --prefix=/sysroot";
in
{
  meta = {
    maintainers = with lib.maintainers; [ guelakais ];
  };

  options.system.tmpfiles.seedfiles = {
    enable = lib.mkEnableOption "seedfiles as the tmpfiles implementation";

    package = lib.mkPackageOption pkgs "seedfiles" { };
  };

  config = lib.mkMerge [

    (lib.mkIf (config.system.tmpfiles.seedfiles.enable) {
      system.tmpfiles.systemd.enable = false;
      systemd.services.systemd-tmpfiles-setup = {
        description = "Create Volatile Files and Directories";
        documentation = [ "man:tmpfiles.d(5)" ];
        wantedBy = [ "sysinit.target" ];
        after = [
          "local-fs.target"
          "systemd-sysusers.service"
          "systemd-journald.service"
        ];
        before = [
          "sysinit.target"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig = {
          DefaultDependencies = false;
          RefuseManualStop = true;
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = setup;
          SuccessExitStatus = [
            "DATAERR"
            "CANTCREAT"
          ];
          ImportCredential = [
            "tmpfiles.*"
            "login.motd"
            "login.issue"
            "network.hosts"
            "ssh.authorized_keys.root"
          ];
        };
      };

      systemd.services.systemd-tmpfiles-setup-dev-early = {
        description = "Create Static Device Nodes in /dev gracefully";
        documentation = [ "man:tmpfiles.d(5)" ];
        wantedBy = [ "sysinit.target" ];
        after = [ "systemd-sysusers.service" ];
        before = [
          "sysinit.target"
          "shutdown.target"
          "systemd-tmpfiles-setup-dev.service"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig = {
          DefaultDependencies = false;
          RefuseManualStop = true;
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = setupDevEarly;
          SuccessExitStatus = [
            "DATAERR"
            "CANTCREAT"
          ];
        };
      };

      systemd.services.systemd-tmpfiles-setup-dev = {
        description = "Create Static Device Nodes in /dev";
        documentation = [ "man:tmpfiles.d(5)" ];
        wantedBy = [ "sysinit.target" ];
        after = [
          "local-fs-pre.target"
          "systemd-sysusers.service"
          "systemd-tmpfiles-setup-dev-early.service"
        ];
        before = [
          "sysinit.target"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig = {
          DefaultDependencies = false;
          RefuseManualStop = true;
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = setupDev;
          SuccessExitStatus = [
            "DATAERR"
            "CANTCREAT"
          ];
        };
      };

      systemd.services.systemd-tmpfiles-clean = {
        description = "Cleanup of Temporary Directories";
        documentation = [ "man:tmpfiles.d(5)" ];
        wants = [ "tmp.mount" ];
        after = [
          "local-fs.target"
          "time-set.target"
        ];
        before = [ "shutdown.target" ];
        conflicts = [ "shutdown.target" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig = {
          Type = "oneshot";
          ExecStart = clean;
          SuccessExitStatus = [ "DATAERR" ];
          IOSchedulingClass = "idle";
        };
      };

      systemd.timers.systemd-tmpfiles-clean = {
        description = "Daily Cleanup of Temporary Directories";
        documentation = [ "man:tmpfiles.d(5)" ];
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnStartupSec = "15min";
          OnUnitActiveSec = "1d";
        };
      };

      # Used by switch-to-configuration.
      systemd.services.systemd-tmpfiles-resetup = {
        description = "Re-setup tmpfiles on a system that is already running.";
        requiredBy = [ "sysinit-reactivation.target" ];
        after = [
          "local-fs.target"
          "systemd-sysusers.service"
          "systemd-journald.service"
        ];
        before = [
          "sysinit-reactivation.target"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        restartTriggers = [ config.environment.etc."tmpfiles.d".source ];
        unitConfig.DefaultDependencies = false;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = resetup;
          SuccessExitStatus = [
            "DATAERR"
            "CANTCREAT"
          ];
          ImportCredential = [
            "tmpfiles.*"
            "login.motd"
            "login.issue"
            "network.hosts"
            "ssh.authorized_keys.root"
          ];
        };
      };

      boot.initrd.systemd = {
        storePaths = [
          cfg.package
          setupDevEarly
          setupDev
          setup
          resetup
          setupSysroot
        ];

        services.systemd-tmpfiles-setup-dev-early = {
          description = "Create Static Device Nodes in /dev gracefully";
          wantedBy = [ "initrd.target" ];
          before = [
            "initrd.target"
            "shutdown.target"
            "systemd-tmpfiles-setup-dev.service"
          ];
          conflicts = [ "shutdown.target" ];
          unitConfig = {
            DefaultDependencies = false;
            RefuseManualStop = true;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = setupDevEarly;
            SuccessExitStatus = [
              "DATAERR"
              "CANTCREAT"
            ];
          };
        };

        services.systemd-tmpfiles-setup-dev = {
          description = "Create Static Device Nodes in /dev";
          wantedBy = [ "initrd.target" ];
          after = [
            "systemd-sysusers.service"
            "systemd-tmpfiles-setup-dev-early.service"
          ];
          before = [
            "initrd.target"
            "shutdown.target"
          ];
          conflicts = [ "shutdown.target" ];
          unitConfig = {
            DefaultDependencies = false;
            RefuseManualStop = true;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = setupDev;
            SuccessExitStatus = [
              "DATAERR"
              "CANTCREAT"
            ];
          };
        };

        services.systemd-tmpfiles-setup = {
          description = "Create Volatile Files and Directories";
          wantedBy = [ "initrd.target" ];
          after = [ "systemd-sysusers.service" ];
          before = [
            "initrd.target"
            "shutdown.target"
          ];
          conflicts = [ "shutdown.target" ];
          unitConfig = {
            DefaultDependencies = false;
            RefuseManualStop = true;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = setup;
            SuccessExitStatus = [
              "DATAERR"
              "CANTCREAT"
            ];
          };
        };

        services.systemd-tmpfiles-setup-sysroot = {
          description = "Create Volatile Files and Directories in the Real Root";
          wantedBy = [ "initrd.target" ];
          after = [ "initrd-fs.target" ];
          before = [
            "initrd.target"
            "shutdown.target"
            "initrd-switch-root.target"
          ];
          conflicts = [
            "shutdown.target"
            "initrd-switch-root.target"
          ];
          unitConfig = {
            DefaultDependencies = false;
            RefuseManualStop = true;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = setupSysroot;
            SuccessExitStatus = [
              "DATAERR"
              "CANTCREAT"
            ];
          };
        };
      };
    })
  ];
}
