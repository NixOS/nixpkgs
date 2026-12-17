{
  pkgs,
  config,
  lib,
  ...
}:

let
  cfg = config.programs.jujutsu;
  tomlFormat = pkgs.formats.toml { };

  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    ;

  inherit (lib.types)
    submodule
    nullOr
    either
    str
    listOf
    ;

in
{
  meta.maintainers = pkgs.jujutsu.meta.maintainers;

  options.programs.jujutsu = {
    enable = mkEnableOption "`jujutsu`, a powerful Git-compatible VCS";

    settings = mkOption {
      type = submodule {
        freeformType = tomlFormat.type;
      };

      default = { };
      description = ''
        Generates the system-wide config.toml file, located at {file}`/etc/jj/config.toml`.
        Refer to <https://docs.jj-vcs.dev/latest/config> for details on supported values.
      '';
    };

    package = mkPackageOption pkgs "jujutsu" { };
  };

  config = mkIf cfg.enable {
    environment = {
      systemPackages = [ cfg.package ];

      etc."jj/config.toml".source = tomlFormat.generate "jujutsu-config.toml" cfg.settings;
    };
  };
}
