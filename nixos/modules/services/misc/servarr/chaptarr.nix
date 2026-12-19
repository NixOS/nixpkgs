{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.chaptarr;
  servarr = import ./settings-options.nix { inherit lib pkgs; };
in
{
  options = {
    services.chaptarr = {
      enable = lib.mkEnableOption "Chaptarr, an audiobook and eBook collection manager";

      dataDir = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/chaptarr/";
        description = "The directory where Chaptarr stores its data files.";
      };

      package = lib.mkPackageOption pkgs "chaptarr" { };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Open ports in the firewall for Chaptarr
        '';
      };

      settings = servarr.mkServarrSettingsOptions "chaptarr" 8789;

      environmentFiles = servarr.mkServarrEnvironmentFiles "chaptarr";

      user = lib.mkOption {
        type = lib.types.str;
        default = "chaptarr";
        description = ''
          User account under which Chaptarr runs.
        '';
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "chaptarr";
        description = ''
          Group under which Chaptarr runs.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.settings."10-chaptarr".${cfg.dataDir}.d = {
      inherit (cfg) user group;
      mode = "0700";
    };

    systemd.services.chaptarr = {
      description = "Chaptarr";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      environment =
        servarr.mkServarrSettingsEnvVars "CHAPTARR" cfg.settings // servarr.commonDotnetEnvVars;

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        EnvironmentFile = cfg.environmentFiles;
        ExecStart = "${cfg.package}/bin/Chaptarr -nobrowser -data='${cfg.dataDir}'";
        Restart = "on-failure";
      };
    };

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.settings.server.port ];
    };

    users.users = lib.mkIf (cfg.user == "chaptarr") {
      chaptarr = {
        description = "Chaptarr service";
        home = cfg.dataDir;
        group = cfg.group;
        isSystemUser = true;
      };
    };

    users.groups = lib.mkIf (cfg.group == "chaptarr") {
      chaptarr = { };
    };
  };
}
