{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.rpcs3;
in
{
  options.programs.rpcs3 = {
    enable = lib.mkEnableOption "RPCS3, a PlayStation 3 emulator and debugger";

    package = lib.mkPackageOption pkgs "rpcs3" { };

    memlockLimit = lib.mkOption {
      type = with lib.types; nullOr (either ints.positive (enum [ "unlimited" ]));
      # RPCS3 sets RLIMIT_MEMLOCK to 2 GiB on startup.
      default = 2097152;
      example = "unlimited";
      description = ''
        Hard limit, in KiB, on the amount of memory a user may lock
        (`RLIMIT_MEMLOCK`). RPCS3 raises its own soft limit to 2 GiB on startup,
        which fails if the hard limit is lower. The default is exactly 2 GiB.

        Set to `null` to leave {option}`security.pam.loginLimits` untouched.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    services.udev.packages = [ cfg.package ];

    security.pam.loginLimits = lib.optional (cfg.memlockLimit != null) {
      domain = "*";
      type = "hard";
      item = "memlock";
      value = toString cfg.memlockLimit;
    };
  };

  meta.maintainers = with lib.maintainers; [ keenanweaver ];
}
