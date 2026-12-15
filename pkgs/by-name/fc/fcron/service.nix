# Non-module dependencies (`importApply`)
{ pkgs }:

# Service module
{
  config,
  lib,
  options,
  ...
}:
let
  inherit (lib)
    getExe
    literalExpression
    mkOption
    mkPackageOption
    optionalString
    types
    ;

  cfg = config.fcron;

  allowDenyFile =
    name: users: pkgs.writeText "fcron.${name}" (lib.concatMapStrings (u: "${u}\n") users);

  fcronConf = pkgs.writeText "fcron.conf" ''
    fcrontabs   =       /var/spool/fcron
    pidfile     =       /run/fcron.pid
    fifofile    =       /run/fcron.fifo
    fcronallow  =       ${allowDenyFile "allow" cfg.allow}
    fcrondeny   =       ${allowDenyFile "deny" cfg.deny}
    shell       =       /bin/sh
    sendmail    =       ${cfg.sendmail}
    editor      =       ${cfg.editor}
  '';

  mkIntOption =
    defaultInt: description:
    lib.mkOption {
      default = defaultInt;
      description = description;
      type = types.int;
    };

  mkStrOption =
    default: description:
    lib.mkOption {
      inherit default description;
      type = types.str;
    };

  mkStrListOption =
    list: description:
    lib.mkOption {
      default = list;
      description = description;
      type = types.listOf types.str;
    };

  systab = pkgs.writeText "fcron-systab" ''
    SHELL=${getExe cfg.systemCronJobs.shell}
    PATH=${cfg.systemCronJobs.path}
    ${optionalString (cfg.systemCronJobs.mailto != null) ''
      MAILTO="${cfg.systemCronJobs.mailto}"
    ''}
    NIX_CONF_DIR=/etc/nix
    ${lib.concatMapStrings (job: job + "\n") cfg.systemCronJobs.jobs}
    ${cfg.systab}
  '';
in
{
  _class = "service";

  options = {
    fcron = {
      package = mkPackageOption pkgs "fcron" {
        example = "pkgs.fcron";
        extraDescription = "The fcron package that provided this module.";
      };

      allow = mkStrListOption [ "all" ] ''
        Users allowed to use fcrontab and fcrondyn (one name per
        line, `all` for everyone).
      '';

      deny = mkStrListOption [ ] "Users forbidden from using fcron.";

      maxSerialJobs = mkIntOption 1 "Maximum number of serial jobs which can run simultaneously.";

      queuelen = mkIntOption 0 "Number of jobs the serial queue and the lavg queue can contain.";

      systab = mkOption {
        type = types.lines;
        default = "";
        description = ''The "system" crontab contents.'';
      };

      systemCronJobs = mkOption {
        description = "Structured settings used to generate the system fcrontab.";
        default = { };
        type = types.submodule {
          options = {
            shell = mkPackageOption pkgs "zsh" {
              example = "bash";
              extraDescription = "The shell used for system cron jobs.";
            };

            path = mkStrOption "/run/current-system/sw/bin:/run/current-system/sw/sbin" "PATH value used for system cron jobs.";

            mailto = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Email address to which job output will be mailed.";
            };

            jobs = mkStrListOption [ ] "System cron job lines to include in the generated systab." // {
              example = literalExpression ''[ "* * * * * root echo hello" ]'';

            };
          };
        };
      };

      sendmail = mkStrOption "/run/wrappers/bin/sendmail" "Path to the sendmail-compatible binary used by fcron.";

      editor = mkStrOption "/run/current-system/sw/bin/vi" "Path to the editor used by fcrontab.";

    };
  };

  config = {
    process.argv = [
      (lib.getExe' cfg.package "fcron")
      "-f"
      "-c"
      "${fcronConf}"
      "-m"
      (toString cfg.maxSerialJobs)
    ]
    ++ lib.optionals (cfg.queuelen > 0) [
      "-q"
      (toString cfg.queuelen)
    ];

    # Expose generated files for inspection and for systemd integration.
    configData."fcron.conf".source = fcronConf;
    configData."fcron.allow".source = allowDenyFile "allow" cfg.allow;
    configData."fcron.deny".source = allowDenyFile "deny" cfg.deny;
    configData."systab".source = systab;
  }
  // lib.optionalAttrs (options ? systemd) {
    systemd.service = {
      description = "fcron daemon";
      documentation = [ "man:fcron(8)" ];
      after = [ "local-fs.target" ];
      wantedBy = [ "multi-user.target" ];

      path = [ cfg.package ];

      preStart = ''
        install --mode 0770 --directory /var/spool/fcron
        ${lib.getExe' cfg.package "fcrontab"} -u systab -c ${fcronConf} - < ${systab}
      '';

      serviceConfig = {
        Type = "simple";
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ guelakais ];
}
