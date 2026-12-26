{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    escapeShellArg
    literalExpression
    mapAttrs'
    mkIf
    mkOption
    nameValuePair
    optionalString
    types
    ;

  cfg = config.systemd.stateMigrations;

  # `EX_CONFIG`: can't use the state, change the configuration or state file
  refusalStatus = 78;

  enabled = lib.filterAttrs (_: m: m.enable) cfg;

  migrationType = types.submodule (
    { name, ... }:
    {
      options = {
        units = mkOption {
          type = types.listOf types.str;
          readOnly = true;
          default = [ "${name}-migrate-pre" ];
          defaultText = lib.literalMD "names of the services this entry makes";
          description = ''
            Names of the services this entry makes when enabled.
            Target `<name>-migrate` is not in this list.
          '';
        };

        enable = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Enable the migrations. You can enable this and update a package in
            the same deployment.
          '';
        };

        version = mkOption {
          type = types.str;
          description = ''
            Version of the deployed application, normally `cfg.package.version`.
            Migrations advance the recorded state to this version.
          '';
          example = literalExpression "config.services.pixelfed.package.version";
        };

        stateFile = mkOption {
          type = types.path;
          description = ''
            File with the state version. Must live on the same storage as the
            state, so restoring backups also restores their version record.
          '';
          example = "/var/lib/pixelfed/.nixos-state-migration";
        };

        freshInstallTest = mkOption {
          type = types.nullOr types.lines;
          default = null;
          description = ''
            Commands to check if we have state yet, if there is no `stateFile`.
            If fresh, runs `onFreshInstall`.

            Exit status 0 means "fresh", 1 means "already has data". Any other
            status means we can't tell, and aborts the migration.
          '';
        };

        installedVersion = mkOption {
          type = types.nullOr types.lines;
          default = null;
          description = ''
            Script to print the state version of an existing installation.
            Aborts when this fails, or returns empty.
          '';
        };

        onFreshInstall = mkOption {
          type = types.lines;
          default = "";
          description = ''
            Script run if we had no state yet.
          '';
        };

        onUpgrade = mkOption {
          type = types.lines;
          default = "";
          description = ''
            Script for commands to run each upgrade.
          '';
        };

        backup = mkOption {
          type = types.lines;
          default = "";
          description = ''
            Backup script; writes to the directory in the `BACKUP` env var.
          '';
        };

        onDowngrade = mkOption {
          type = types.enum [
            "refuse"
            "warn"
            "ignore"
          ];
          default = "refuse";
          description = ''
            How to handle downgrades: `refuse` fails the migration (exit
            status 78), `ignore` records the old version, `warn` also warns.
          '';
        };

        maxSkip = mkOption {
          type = types.nullOr (
            types.enum [
              "major"
              "minor"
            ]
          );
          default = null;
          description = ''
            Refuse upgrades when a release series is skipped.
          '';
        };

        before = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = ''
            Units to run after the migration, if they succeed.
          '';
          example = [ "phpfpm-pixelfed.service" ];
        };

        after = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = ''
            Units the migration is ordered after.
          '';
        };

        requires = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Units the generated unit depends on.";
        };

        backupDir = mkOption {
          type = types.path;
          default = "/var/lib/nixos/state-migrations/${name}";
          defaultText = literalExpression ''"/var/lib/nixos/state-migrations/''${name}"'';
          description = ''
            Directory where {option}`backup` writes.
          '';
        };

        serviceConfig = mkOption {
          type = types.attrs;
          default = { };
          description = ''
            Extra service configuration for the generated unit. `Type`,
            `RemainAfterExit`, `RestartPreventExitStatus` and `ExecStart` are
            set by this module.
          '';
        };

        path = mkOption {
          type = types.listOf (types.either types.package types.str);
          default = [ ];
          description = "Packages added to `PATH` for the generated unit.";
        };

        environment = mkOption {
          type = types.attrsOf (
            types.nullOr (
              types.oneOf [
                types.str
                types.path
                types.package
              ]
            )
          );
          default = { };
          description = "Environment variables set for the generated unit.";
        };
      };
    }
  );

  # append so `path` comes first
  runnerPath = lib.makeBinPath [ pkgs.coreutils ];

  mkScript = name: text: pkgs.writeShellScript name ("set -e\n" + text);

  renderBackup = name: m: ''
    ${optionalString (m.backup != "") ''
      BACKUP=${escapeShellArg "${m.backupDir}/upgrade-${m.version}"}
      export BACKUP
      rm -rf "$BACKUP"
      mkdir -p "$BACKUP"
      log "backing up into $BACKUP"
      ${mkScript "${name}-backup" m.backup}
    ''}
  '';

  # the argument (`$1`) switches phase
  runner =
    name: m:
    pkgs.writeShellScript "${name}-state-migration" ''
      set -e

      export PATH="''${PATH:+$PATH:}${runnerPath}"

      PHASE="$1"
      MIGRATION_NAME=${escapeShellArg name}
      MIGRATION_TO=${escapeShellArg m.version}
      STATE_FILE=${escapeShellArg (toString m.stateFile)}
      export MIGRATION_NAME MIGRATION_TO

      log() {
        echo "state-migration[$MIGRATION_NAME/$PHASE]: $*"
      }

      # check $1 sorts before $2
      version_lt() {
        [ "$1" != "$2" ] &&
          [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n1)" = "$1" ]
      }

      # first number of a dot-separated field, default 0
      version_field() {
        local f
        f="$(printf '%s' "$1" | cut -d. -f"$2" | tr -cd '0-9')"
        printf '%s' "''${f:-0}"
      }

      read_stamp() {
        stamped_version=""
        stamped_phase=""
        stamped_previous=""
        [ -e "$STATE_FILE" ] || return 0
        while IFS='=' read -r key value; do
          case "$key" in
            version) stamped_version="$value" ;;
            phase) stamped_phase="$value" ;;
            previous) stamped_previous="$value" ;;
          esac
        done < "$STATE_FILE"
      }

      write_stamp() {
        mkdir -p "$(dirname "$STATE_FILE")"
        {
          printf 'version=%s\n' "$1"
          printf 'phase=%s\n' "$2"
          if [ -n "''${3:-}" ]; then
            printf 'previous=%s\n' "$3"
          fi
        } > "$STATE_FILE.tmp"
        mv -f "$STATE_FILE.tmp" "$STATE_FILE"
      }

      # `onUpgrade`, from `FROM` to `MIGRATION_TO`
      run_upgrade() {
        ${optionalString (m.onUpgrade != "") (mkScript "${name}-on-upgrade" m.onUpgrade)}
        write_stamp "$MIGRATION_TO" complete "$FROM"
      }

      read_stamp

      if [ -z "$stamped_version" ]; then
        ${
          if m.freshInstallTest == null then
            "fresh=1"
          else
            ''
              if ${pkgs.writeShellScript "${name}-fresh-install-test" m.freshInstallTest}; then
                fresh=1
              else
                status=$?
                if [ "$status" -gt 1 ]; then
                  log "cannot tell whether this installation is fresh: the test exited with status $status"
                  exit "$status"
                fi
                fresh=0
              fi
            ''
        }
        if [ "$fresh" -eq 1 ]; then
          log "fresh installation, initialising at version $MIGRATION_TO"
          ${optionalString (m.onFreshInstall != "") (mkScript "${name}-fresh-install" m.onFreshInstall)}
          write_stamp "$MIGRATION_TO" complete
          exit 0
        fi
        ${
          if m.installedVersion == null then
            ''
              log "existing installation without a recorded version, recording $MIGRATION_TO without migrating"
              write_stamp "$MIGRATION_TO" complete
              exit 0
            ''
          else
            ''
              status=0
              detected="$(${mkScript "${name}-installed-version" m.installedVersion})" || status=$?
              if [ "$status" -ne 0 ]; then
                log "cannot tell which version this installation is at: the probe exited with status $status"
                exit "$status"
              fi
              if [ -z "$detected" ]; then
                log "cannot tell which version this installation is at: the probe printed nothing"
                log "write version=<version> and phase=complete to $STATE_FILE by hand"
                exit ${toString refusalStatus}
              fi
              log "existing installation without a recorded version, found version $detected"
              if [ "$detected" = "$MIGRATION_TO" ]; then
                write_stamp "$MIGRATION_TO" complete
                exit 0
              fi
              stamped_version="$detected"
              stamped_phase=complete
            ''
        }
      fi

      if [ "$stamped_version" = "$MIGRATION_TO" ]; then
        if [ "$stamped_phase" = complete ]; then
          log "state is already at version $MIGRATION_TO"
          exit 0
        fi
      fi

      if version_lt "$MIGRATION_TO" "$stamped_version"; then
        ${
          {
            refuse = ''
              log "refusing to move from version $stamped_version back to $MIGRATION_TO: these migrations are one-way"
              exit ${toString refusalStatus}
            '';
            warn = ''
              log "WARNING: moving from version $stamped_version back to $MIGRATION_TO without migrating; state may be incompatible"
              write_stamp "$MIGRATION_TO" complete
              exit 0
            '';
            ignore = ''
              write_stamp "$MIGRATION_TO" complete
              exit 0
            '';
          }
          .${m.onDowngrade}
        }
      fi

      if [ "$stamped_phase" != complete ]; then
        log "$STATE_FILE records the unknown phase $stamped_phase; refusing to migrate to $MIGRATION_TO"
        log "fix $STATE_FILE by hand"
        exit ${toString refusalStatus}
      fi

      FROM="$stamped_version"
      MIGRATION_FROM="$FROM"
      export MIGRATION_FROM

      ${optionalString (m.maxSkip != null) ''
        from_major="$(version_field "$FROM" 1)"
        to_major="$(version_field "$MIGRATION_TO" 1)"
        from_minor="$(version_field "$FROM" 2)"
        to_minor="$(version_field "$MIGRATION_TO" 2)"
        if [ "$((to_major - from_major))" -gt 1 ]; then
          log "refusing to upgrade from $FROM to $MIGRATION_TO: at least one major release series is skipped"
          exit ${toString refusalStatus}
        fi
        ${optionalString (m.maxSkip == "minor") ''
          if [ "$to_major" -eq "$from_major" ] && [ "$((to_minor - from_minor))" -gt 1 ]; then
            log "refusing to upgrade from $FROM to $MIGRATION_TO: at least one minor release series is skipped"
            exit ${toString refusalStatus}
          fi
          if [ "$((to_major - from_major))" -eq 1 ] && [ "$to_minor" -gt 0 ]; then
            log "refusing to upgrade from $FROM to $MIGRATION_TO: at least one minor release series is skipped"
            exit ${toString refusalStatus}
          fi
        ''}
      ''}

      log "migrating from $FROM to $MIGRATION_TO"
      ${renderBackup name m}
      run_upgrade
    '';

  commonUnit = name: m: phase: {
    inherit (m) path environment;
    serviceConfig = {
      SyslogIdentifier = "${name}-migrate-${phase}";
    }
    // m.serviceConfig
    // {
      Type = "oneshot";
      RemainAfterExit = true;
      RestartPreventExitStatus = refusalStatus;
    };
  };

  preUnits = mapAttrs' (
    name: m:
    nameValuePair "${name}-migrate-pre" (
      lib.recursiveUpdate (commonUnit name m "pre") {
        description = "State migrations for ${name} (pre-deploy)";
        wantedBy = [ "multi-user.target" ];
        inherit (m) after requires;
        before = m.before;
        requiredBy = m.before;
        serviceConfig.ExecStart = "${runner name m} pre";
      }
    )
  ) enabled;

  targets = mapAttrs' (
    name: m:
    nameValuePair "${name}-migrate" {
      description = "${name} and its state migrations";
      wantedBy = [ "multi-user.target" ];
      wants = [
        "${name}-migrate-pre.service"
      ]
      ++ m.before;
    }
  ) enabled;

in
{
  options.systemd.stateMigrations = mkOption {
    type = types.attrsOf migrationType;
    default = { };
    description = ''
      Migrations for state when deploying a new version, if `enable`d.
    '';
  };

  config = mkIf (enabled != { }) {
    assertions = lib.concatLists (
      lib.mapAttrsToList (name: m: [
        {
          assertion = m.version != "";
          message = "systemd.stateMigrations.${name}.version must not be empty.";
        }
      ]) enabled
    );

    systemd.services = preUnits;
    systemd.targets = targets;
  };
}
