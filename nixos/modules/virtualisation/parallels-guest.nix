{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  prl-tools = config.hardware.parallels.package;
in

{

  imports = [
    (mkRemovedOptionModule [
      "hardware"
      "parallels"
      "autoMountShares"
    ] "Shares are always automatically mounted since Parallels Desktop 20.")
  ];

  options = {
    hardware.parallels = {

      enable = mkOption {
        type = types.bool;
        default = false;
        description = ''
          This enables Parallels Tools for Linux guests.
        '';
      };

      package = lib.mkPackageOption pkgs "prl-tools" { };
    };

  };

  config = mkIf config.hardware.parallels.enable {

    services.udev.packages = [ prl-tools ];

    environment.systemPackages = [ prl-tools ];

    boot.extraModulePackages = [ prl-tools ];

    services.timesyncd.enable = false;

    # Parallels Desktop 26+ mounts shared folders under /mnt/psf by default.
    # prltoolsd tries to create subdirectories there at runtime, which fails
    # if /mnt/psf does not exist. Create it declaratively via tmpfiles.
    systemd.tmpfiles.rules = [
      "d /mnt/psf 0755 root root - -"
    ];

    systemd.services.prltoolsd = {
      description = "Parallels Tools Service";
      wantedBy = [ "multi-user.target" ];
      after = [ "cups.service" ];
      # prltoolsd mount scripts invoke coreutils (tail, mkdir, chmod)
      # and gnused (sed) without inheriting the service PATH in all
      # code paths. Make them available alongside prl-tools.
      path = [
        prl-tools
        pkgs.coreutils
        pkgs.gnused
      ];
      serviceConfig = {
        ExecStart = "${prl-tools}/bin/prltoolsd -f";
        WorkingDirectory = "${prl-tools}/bin";
      };
    };

    systemd.user.services.prlcc = {
      description = "Parallels Control Center";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      path = [ prl-tools ];
      unitConfig = {
        # Do not start desktop integration tools in display manager greeters
        # (including greeters using non-system UIDs such as GDM's gdm-greeter),
        # which would expose host clipboard/DnD on the login screen and hold
        # Parallels' graphical console ownership across login.
        ConditionUser = "!@system";
        ConditionEnvironment = "!XDG_SESSION_CLASS=greeter";
      };
      serviceConfig = {
        ExecStart = "${prl-tools}/bin/prlcc";
        WorkingDirectory = "${prl-tools}/bin";
        # Let prlcc terminate its helper processes (prlcp, prldnd, prlshprof)
        # itself before systemd kills leftovers, avoiding Wayland cleanup
        # crashes when helpers are signaled concurrently.
        KillMode = "mixed";
        # prlcc can hang while releasing graphical console ownership during
        # session teardown; cap the stop wait instead of hitting the 90s default.
        TimeoutStopSec = "5s";
      };
    };
  };

  meta.maintainers = with maintainers; [ codgician ];
}
