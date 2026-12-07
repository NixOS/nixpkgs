{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.system.tmpfiles.seedfiles;
  tmpfilesCfg = config.systemd.tmpfiles;
  initrdCfg = config.boot.initrd.systemd.tmpfiles;
  systemd = config.systemd.package;
  command = lib.getExe cfg.package;

  escapeArgument = lib.strings.escapeC [
    "\t"
    "\n"
    "\r"
    " "
    "\\"
  ];
  hasTmpfilesPrefix = lib.hasPrefix "tmpfiles.d/";
  removeTmpFilesPrefix = lib.removePrefix "tmpfiles.d/";

  settingsEntryToRule = path: entry: ''
    '${entry.type}' '${path}' '${entry.mode}' '${entry.user}' '${entry.group}' '${entry.age}' ${escapeArgument entry.argument}
  '';

  pathsToRules = lib.mapAttrsToList (
    path: types: lib.concatStrings (lib.mapAttrsToList (_type: settingsEntryToRule path) types)
  );

  mkRuleFileContent = paths: lib.concatStrings (pathsToRules paths);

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

  config = lib.mkIf cfg.enable {
    system.tmpfiles.systemd.enable = lib.mkDefault false;

    warnings =
      let
        paths = lib.filter (path: path != null && lib.hasPrefix "/etc/tmpfiles.d/" path) (
          map (path: path.target) config.boot.initrd.systemd.storePaths
        );
      in
      lib.optional (lib.length paths > 0) (
        lib.concatStringsSep " " [
          "Files inside /etc/tmpfiles.d in the initrd need to be created with"
          "boot.initrd.systemd.tmpfiles.settings."
          "Creating them by hand using boot.initrd.systemd.contents or"
          "boot.initrd.systemd.storePaths will lead to errors in the future."
          "Found these problematic files: ${lib.concatStringsSep ", " paths}"
        ]
      )
      ++ (lib.flatten (
        lib.mapAttrsToList (
          name: paths:
          lib.mapAttrsToList (
            path: entries:
            lib.mapAttrsToList (
              type': entry:
              lib.optional (lib.match ''.*\\([nrt]|x[0-9A-Fa-f]{2}).*'' entry.argument != null) (
                lib.concatStringsSep " " [
                  "The argument option of ${name}.${type'}.${path} appears to"
                  "contain escape sequences, which will be escaped again."
                  "Unescape them if this is not intended: \"${entry.argument}\""
                ]
              )
            ) entries
          ) paths
        ) tmpfilesCfg.settings
      ));

    environment.etc = {
      "tmpfiles.d".source =
        (pkgs.symlinkJoin {
          name = "tmpfiles.d";
          paths = map (p: p + "/lib/tmpfiles.d") tmpfilesCfg.packages;
          postBuild = ''
            for i in $(cat $pathsPath); do
              (test -d "$i" && test $(ls "$i"/*.conf | wc -l) -ge 1) || (
                echo "ERROR: The path '$i' from systemd.tmpfiles.packages contains no *.conf files."
                exit 1
              )
            done
          ''
          + lib.concatMapStrings (
            name:
            lib.optionalString (hasTmpfilesPrefix name) ''
              rm -f $out/${removeTmpFilesPrefix name}
            ''
          ) config.system.build.etc.passthru.targets;
        })
        + "/*";
      "mtab" = {
        mode = "direct-symlink";
        source = "/proc/mounts";
      };
    };

    systemd.tmpfiles.packages = [
      # Default tmpfiles rules provided by systemd
      (pkgs.runCommand "systemd-default-tmpfiles" { } ''
        mkdir -p $out/lib/tmpfiles.d
        cd $out/lib/tmpfiles.d

        ln -s "${systemd}/example/tmpfiles.d/credstore.conf"
        ln -s "${systemd}/example/tmpfiles.d/home.conf"
        ln -s "${systemd}/example/tmpfiles.d/journal-nocow.conf"
        ${lib.optionalString systemd.withPortabled ''ln -s "${systemd}/example/tmpfiles.d/portables.conf"''}
        ln -s "${systemd}/example/tmpfiles.d/static-nodes-permissions.conf"
        ln -s "${systemd}/example/tmpfiles.d/systemd.conf"
        ln -s "${systemd}/example/tmpfiles.d/systemd-nologin.conf"
        ${lib.optionalString systemd.withMachined ''ln -s "${systemd}/example/tmpfiles.d/systemd-nspawn.conf"''}
        ln -s "${systemd}/example/tmpfiles.d/systemd-tmp.conf"
        ln -s "${systemd}/example/tmpfiles.d/tmp.conf"
        ln -s "${systemd}/example/tmpfiles.d/var.conf"
        ln -s "${systemd}/example/tmpfiles.d/x11.conf"
      '')
      # User-specified tmpfiles rules
      (pkgs.writeTextFile {
        name = "nixos-tmpfiles.d";
        destination = "/lib/tmpfiles.d/00-nixos.conf";
        text = ''
          # This file is created automatically and should not be modified.
          # Please change the option ‘systemd.tmpfiles.rules’ instead.

          ${lib.concatStringsSep "\n" tmpfilesCfg.rules}
        '';
      })
    ]
    ++ (lib.mapAttrsToList (
      name: paths: pkgs.writeTextDir "lib/tmpfiles.d/${name}.conf" (mkRuleFileContent paths)
    ) tmpfilesCfg.settings);

    systemd.tmpfiles.rules = [
      "d  /run/lock                          0755 root root - -"
      "d  /var/db                            0755 root root - -"
      "L  /var/lock                          -    -    -    - ../run/lock"
    ]
    # Boot-time cleanup
    ++ [
      "R! /etc/group.lock                    -    -    -    - -"
      "R! /etc/passwd.lock                   -    -    -    - -"
      "R! /etc/shadow.lock                   -    -    -    - -"
    ];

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

      contents."/etc/tmpfiles.d" = lib.mkIf (initrdCfg.settings != { }) {
        source = pkgs.linkFarm "initrd-tmpfiles.d" (
          lib.mapAttrsToList (name: paths: {
            name = "${name}.conf";
            path = pkgs.writeText "${name}.conf" (mkRuleFileContent paths);
          }) initrdCfg.settings
        );
      };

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
        after = [ "systemd-tmpfiles-setup-dev-early.service" ];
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
        after = [ "initrd-root-fs.target" ];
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
        wantedBy = [ "initrd.target" ];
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
          ImportCredential = [
            "tmpfiles.*"
            "login.motd"
            "login.issue"
            "network.hosts"
            "ssh.authorized_keys.root"
          ];
        };
      };
    };
  };
}
