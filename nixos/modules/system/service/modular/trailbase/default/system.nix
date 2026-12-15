{ lib, ... }:
{
  _class = "service";
  imports = [ ./default.nix ];
  meta = {
    maintainers = [ lib.maintainers.lucasew ];
    teams = [ lib.teams.ngi ];
  };
  config = {
    systemd.service = {
      description = "TrailBase";
      after = [ "network.target" ];
      wants = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        Restart = "on-failure";
        DynamicUser = true;
        StateDirectory = "trailbase";
        StateDirectoryMode = "0700";
        WorkingDirectory = "%S/trailbase";
        UMask = "0077";
      };
    };
  };
}
