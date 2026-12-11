{
  pkgs,
  config,
  lib,
  ...
}:

let
  cfg = config.services.envfs;
  mounts = {
    "/usr/bin" = {
      device = "none";
      fsType = "envfs";
      options = [
<<<<<<< HEAD
<<<<<<< HEAD
        "bind-mount=/bin"
=======
<<<<<<< HEAD
        "bind-mount=/bin"
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        "bind-mount=/bin"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        "fallback-path=${
          pkgs.runCommand "fallback-path" { } (
            ''
              mkdir -p $out
              ln -s ${config.environment.usrbinenv} $out/env
              ln -s ${config.environment.binsh} $out/sh
            ''
            + cfg.extraFallbackPathCommands
          )
        }"
        "nofail"
      ];
    };
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # We need to bind-mount /bin to /usr/bin, because otherwise upgrading
    # from envfs < 1.0.5 will cause having the old envs with no /bin bind mount.
    # Systemd is smart enough to not mount /bin if it's already mounted.
    "/bin" = {
      device = "/usr/bin";
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
    };
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
in
{
  options = {
    services.envfs = {
      enable = lib.mkEnableOption "Envfs filesystem" // {
        description = ''
          Fuse filesystem that returns symlinks to executables based on the PATH
          of the requesting process. This is useful to execute shebangs on NixOS
          that assume hard coded locations in locations like /bin or /usr/bin
          etc.
        '';
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.envfs;
        defaultText = lib.literalExpression "pkgs.envfs";
        description = "Which package to use for the envfs.";
      };

      extraFallbackPathCommands = lib.mkOption {
        type = lib.types.lines;
        default = "";
        example = "ln -s $''{pkgs.bash}/bin/bash $out/bash";
        description = "Extra commands to run in the package that contains fallback executables in case not other executable is found";
      };
    };
  };
  config = lib.mkIf (cfg.enable) {
    environment.systemPackages = [ cfg.package ];
    # we also want these mounts in virtual machines.
    fileSystems = if config.virtualisation.qemu ? package then lib.mkVMOverride mounts else mounts;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # We no longer need those when using envfs
    system.activationScripts.usrbinenv = lib.mkForce "";
    system.activationScripts.binsh = lib.mkForce "";

    # Disabling the activation scripts above prevents the creation of
    # 2 directories, which would normally be created just before
    # switch-root at stage1. This only affects fresh installations or
    # systems using impermanence/tmpfs root, where these directories
    # don't persist from a previous activation.
    boot.initrd.systemd.tmpfiles.settings = {
      "50-envfs" = {
        # During switch-root, systemd's base_filesystem_create_fd() creates an
        # empty /usr. Later at stage2, systemd initialize_runtime() checks
        # dir_is_empty("/usr/"), which returns 1 for an empty but existing
        # directory causing a fatal boot failure: "Refusing to run in
        # unsupported environment where /usr/ is not populated."
        "/sysroot/usr/bin" = {
          d = {
            group = "root";
            mode = "0755";
            user = "root";
          };
        };
        # During switch-root, base_filesystem_create_fd() creates a symlink
        # /bin -> /usr/bin if /bin does not exist. systemd-fstab-generator then
        # canonicalizes the /bin fstab entry through this symlink, producing a
        # duplicate usr-bin.mount. Create /bin to avoid this behaviour.
        "/sysroot/bin" = {
          d = {
            group = "root";
            mode = "0755";
            user = "root";
          };
        };
      };
    };
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # envfs provides /usr/bin, including sh and env.
    environment.createBinSh = false;
    environment.createUsrBinEnv = false;

    # systemd refuses to boot with an empty /usr. L+ replaces the /bin
    # directory of older generations.
    boot.initrd.systemd.tmpfiles.settings."50-envfs" = {
      "/sysroot/usr/bin".d = {
        mode = "0755";
        user = "root";
        group = "root";
      };
      "/sysroot/bin"."L+".argument = "usr/bin";
    };

    # Same migration on a switch without reboot.
    systemd.tmpfiles.settings."50-envfs"."/bin"."L+".argument = "usr/bin";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    # We no longer need those when using envfs
    system.activationScripts.usrbinenv = lib.mkForce "";
    system.activationScripts.binsh = lib.mkForce "";

    # Disabling the activation scripts above prevents the creation of
    # 2 directories, which would normally be created just before
    # switch-root at stage1. This only affects fresh installations or
    # systems using impermanence/tmpfs root, where these directories
    # don't persist from a previous activation.
    boot.initrd.systemd.tmpfiles.settings = {
      "50-envfs" = {
        # During switch-root, systemd's base_filesystem_create_fd() creates an
        # empty /usr. Later at stage2, systemd initialize_runtime() checks
        # dir_is_empty("/usr/"), which returns 1 for an empty but existing
        # directory causing a fatal boot failure: "Refusing to run in
        # unsupported environment where /usr/ is not populated."
        "/sysroot/usr/bin" = {
          d = {
            group = "root";
            mode = "0755";
            user = "root";
          };
        };
        # During switch-root, base_filesystem_create_fd() creates a symlink
        # /bin -> /usr/bin if /bin does not exist. systemd-fstab-generator then
        # canonicalizes the /bin fstab entry through this symlink, producing a
        # duplicate usr-bin.mount. Create /bin to avoid this behaviour.
        "/sysroot/bin" = {
          d = {
            group = "root";
            mode = "0755";
            user = "root";
          };
        };
      };
    };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
}
