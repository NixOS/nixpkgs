{
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkOption
    types
    ;

  dependencyType = types.listOf types.str;
in
{
  _class = "service";
  options = {
    openrc.mainCommand = mkOption {
      description = ''
        Main command for the OpenRC init script `command` variable.

        By default, this is set to the first element of {option}`process.argv`.
      '';
      type = types.str;
      default = builtins.head config.process.argv;
      defaultText = lib.literalExpression "builtins.head config.process.argv";
    };

    openrc.mainCommandArgs = mkOption {
      description = ''
        Arguments for the OpenRC init script `command_args` variable.

        By default, this is set to the remaining elements of {option}`process.argv`.
      '';
      type = types.listOf types.str;
      default = builtins.tail config.process.argv;
      defaultText = lib.literalExpression "builtins.tail config.process.argv";
    };

    openrc.service = mkOption {
      description = ''
        OpenRC init script configuration for this modular service.

        This option defines the content of the generated OpenRC init script.
      '';
      type = types.submodule {
        options = {
          description = mkOption {
            type = types.str;
            default = "";
            description = "Description written as `description=` in the init script.";
          };

          commandBackground = mkOption {
            type = types.bool;
            default = true;
            description = "Whether to run the command in the background (`command_background`).";
          };

          pidfile = mkOption {
            type = types.nullOr types.str;
            default = "/run/\${RC_SVCNAME}.pid";
            description = "Path to the pidfile used by OpenRC (`pidfile`).";
          };

          commandUser = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "user:group";
            description = "User (and optionally group) to run the command as (`command_user`).";
          };

          directory = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Working directory for the service (`directory`).";
          };

          umask = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "027";
            description = "Umask for the service process (`umask`).";
          };

          supervisor = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "supervise-daemon";
            description = "Supervisor to use for the service (`supervisor`).";
          };

          startStopDaemonArgs = mkOption {
            type = types.listOf types.str;
            default = [ ];
            description = "Extra arguments passed to start-stop-daemon (`start_stop_daemon_args`).";
          };

          outputLog = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Path to redirect standard output to (`output_log`).";
          };

          errorLog = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Path to redirect standard error to (`error_log`).";
          };

          requiredFiles = mkOption {
            type = dependencyType;
            default = [ ];
            description = "Files that must exist for the service to start (`required_files`).";
          };

          requiredDirs = mkOption {
            type = dependencyType;
            default = [ ];
            description = "Directories that must exist for the service to start (`required_dirs`).";
          };

          runlevels = mkOption {
            type = types.listOf types.str;
            default = [ "default" ];
            description = "OpenRC runlevels this service should be added to.";
          };

          depend = mkOption {
            description = ''
              OpenRC service dependencies, rendered into a `depend()` function.

              Each entry is an OpenRC service name or dependency atom as accepted by
              the corresponding `need`, `want`, `after`, `before`, `use`, `provide`,
              `keyword`, or `config` directive.
            '';
            default = { };
            type = types.submodule {
              options = {
                need = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Hard dependencies (`need`).";
                };
                want = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Soft dependencies (`want`).";
                };
                after = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Order-only dependencies (`after`).";
                };
                before = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Services that should start after this one (`before`).";
                };
                use = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Dependencies that are used when started (`use`).";
                };
                provide = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Virtual dependency names provided by this service (`provide`).";
                };
                keyword = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "OpenRC keywords (`keyword`), e.g. `-shutdown`.";
                };
                config = mkOption {
                  type = dependencyType;
                  default = [ ];
                  description = "Configuration files tracked for restarts (`config`).";
                };
              };
            };
          };

          extraCommands = mkOption {
            type = types.lines;
            default = "";
            description = "Extra shell commands to include in the init script.";
          };
        };
      };
      default = { };
    };

    # Also import openrc logic into sub-services
    # extends the portable `services` option
    services = mkOption {
      type = types.attrsOf (
        types.submoduleWith {
          class = "service";
          modules = [
            ./service.nix
          ];
        }
      );
      # Rendered by the portable docs instead.
      visible = false;
    };
  };
}
