{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.lact;
  configFormat = pkgs.formats.yaml { };
  defaultSettings = {
    version = 7;
    daemon = {
      admin_group = "wheel";
      log_level = "info";
    };
  };
  settings = lib.recursiveUpdate defaultSettings cfg.settings;
  # Inspired by https://github.com/Atemu/nixos-config/blob/287eae40b569b229eebea8b89aea21030560eb64/modules/lact/module.nix#L11-L21
  configFile = pkgs.runCommand "lact-config.yaml" { nativeBuildInputs = [ pkgs.yj ]; } ''
    yj -jy -k < ${(pkgs.formats.json { }).generate "lact-config.json" settings} > $out
  '';
in
{
  meta.maintainers = with lib.maintainers; [
    johnrtitor
    keenanweaver
  ];

  options.services.lact = {
    enable = lib.mkEnableOption null // {
      description = ''
        Whether to enable LACT, a tool for monitoring, configuring and overclocking GPUs.

        ::: {.note}
        If you are on an AMD GPU, it is recommended to enable overdrive mode by using
        `hardware.amdgpu.overdrive.enable = true;` in your configuration.
        See [LACT wiki](https://github.com/ilya-zlobintsev/LACT/wiki/Overclocking-(AMD)) for more information.
        :::
      '';
    };

    package = lib.mkPackageOption pkgs "lact" { };

    settings = lib.mkOption {
      default = { };
      type = lib.types.submodule {
        freeformType = configFormat.type;
      };

      example = lib.literalExpression ''
        {
          gpus."1002:744C-1DA2:E471-0000:03:00.0" = {
            fan_control_enabled = true;
            fan_control_settings = {
              mode = "curve";
              curve = {
                "40" = 0.2;
                "60" = 0.5;
                "80" = 1.0;
              };
            };
          };
        }
      '';

      description = ''
        Settings for LACT, see
        <https://github.com/ilya-zlobintsev/LACT/blob/master/docs/CONFIG.md>
        for supported values.

        The easiest method of acquiring the settings is to delete
        {file}`/etc/lact/config.yaml`, enter your settings and look
        at the file.

        When `settings` is populated, `version` defaults to `${toString defaultSettings.version}`,
        `daemon.log_level` to `"${defaultSettings.daemon.log_level}"` and
        `daemon.admin_group` to `"${defaultSettings.daemon.admin_group}"`.
        Numeric attribute names, such as the temperatures of a fan curve,
        are written as integer keys.

        ::: {.note}
        When `settings` is populated, changes made through the GUI are
        overwritten on the next activation or reboot.
        :::
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    environment.etc."lact/config.yaml" = lib.mkIf (cfg.settings != { }) {
      mode = "0644";
      source = configFile;
    };

    systemd.services.lactd = {
      description = "LACT GPU Control Daemon";
      wantedBy = [ "multi-user.target" ];

      path = [ "/run/wrappers" ];

      # Restart when the config file changes.
      restartTriggers = lib.mkIf (cfg.settings != { }) [ configFile ];
    };
  };
}
