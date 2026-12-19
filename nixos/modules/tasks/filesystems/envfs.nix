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
      # envfs ignores remounts, so this must not change between generations.
      options = [
        "fallback-path=/etc/envfs/fallback-path"
        "nofail"
      ];
    };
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
    environment.etc."envfs/fallback-path".source = pkgs.runCommand "fallback-path" { } (
      ''
        mkdir -p $out
        ln -s ${config.environment.usrbinenv} $out/env
        ln -s ${config.environment.binsh} $out/sh
      ''
      + cfg.extraFallbackPathCommands
    );
    # we also want these mounts in virtual machines.
    fileSystems = if config.virtualisation.qemu ? package then lib.mkVMOverride mounts else mounts;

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
  };
}
