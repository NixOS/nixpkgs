{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.programs.w3m;

  settingsFormat = pkgs.formats.keyValue {
    mkKeyValue = lib.generators.mkKeyValueDefault {
      mkValueString =
        value:
        if lib.isBool value then
          if value then "1" else "0"
        else
          lib.generators.mkValueStringDefault { } value;
    } " ";
  };
in
{
  options.programs.w3m = {
    enable = lib.mkEnableOption "w3m terminal web browser";

    package = lib.mkPackageOption pkgs "w3m" { };

    settings = lib.mkOption {
      inherit (settingsFormat) type;
      default = { };
      description = ''
        w3m options written to {file}`/etc/w3m/config`.
        See {command}`w3m -show-option` for available option names.
      '';
      example = {
        tabstop = 4;
        color = true;
        use_mouse = true;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment = {
      systemPackages = [ cfg.package ];

      etc = lib.mkIf (cfg.settings != { }) {
        "w3m/config".source = settingsFormat.generate "w3m-config" cfg.settings;
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ toastal ];
}
