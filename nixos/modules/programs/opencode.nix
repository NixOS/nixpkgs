{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.opencode;
  settingsFormat = pkgs.formats.json { };
in
{
  options.programs.opencode = {
    enable = lib.mkEnableOption "OpenCode, an open source AI coding agent";

    package = lib.mkPackageOption pkgs "opencode" { };

    settings = lib.mkOption {
      inherit (settingsFormat) type;
      default = { };
      description = ''
        Global OpenCode configuration written to {file}`/etc/opencode/opencode.json`.

        See <https://opencode.ai/docs/config/> for available options.
      '';
      example = lib.literalExpression ''
        {
          model = "anthropic/claude-sonnet-4-5";
          update = "notify";
          compaction = {
            auto = true;
          };
        }
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    environment.etc."opencode/opencode.json" = lib.mkIf (cfg.settings != { }) {
      source = settingsFormat.generate "opencode.json" cfg.settings;
    };
  };

  meta.maintainers = with lib.maintainers; [ guelakais ];
}
