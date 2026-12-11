{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.oo7;
in
{
  options.services.oo7 = {
    enable = lib.mkEnableOption ''
      oo7, a service providing the Secret Service D-Bus API
    '';
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.oo7 ];

    systemd = {
      packages = [ pkgs.oo7-server ];
      user.services.oo7-daemon.wantedBy = [ "default.target" ];
    };

    security = {
<<<<<<< HEAD
<<<<<<< HEAD
      pam.services.login.oo7.enable = true;
=======
<<<<<<< HEAD
<<<<<<< HEAD
      pam.services.login.oo7.enable = true;
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      pam.services = {
        login.oo7.enable = true;
        passwd.oo7.enable = true;
      };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      pam.services.login.oo7.enable = true;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

      wrappers.oo7-daemon = {
        owner = "root";
        group = "root";
        capabilities = "cap_ipc_lock=ep";
        source = "${pkgs.oo7-server}/libexec/oo7-daemon";
      };
    };

    xdg.portal.extraPortals = [ pkgs.oo7-portal ];
  };

  meta = { inherit (pkgs.oo7.meta) maintainers; };
}
