{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.tlrc;
  format = pkgs.formats.toml { };
  configFile = format.generate "tlrc.toml" cfg.settings;
in
{
  options.programs.tlrc = {
    enable = lib.mkEnableOption "tlrc, an official tldr client written in Rust";

    package = lib.mkPackageOption pkgs "tlrc" { };

    settings = lib.mkOption {
      type = format.type;
      default = { };
      example = {
        output = {
          show_title = false;
          compact = true;
        };
      };
      description = ''
        Configuration written to `tlrc.toml`.
        See <https://tldr.sh/tlrc/configuration.html> for supported options.
      '';
    };

    finalPackage = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      visible = false;
      description = "The configured tlrc package.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.tlrc.finalPackage =
      if cfg.settings != { } then
        pkgs.symlinkJoin {
          name = "${lib.getName cfg.package}-configured-${lib.getVersion cfg.package}";
          paths = [ cfg.package ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          preferLocalBuild = true;
          postBuild = ''
            rm $out/bin/tldr
            makeWrapper ${lib.getExe' cfg.package "tldr"} $out/bin/tldr \
              --inherit-argv0 \
              --add-flags ${lib.escapeShellArg "--config ${configFile}"}
          '';
          inherit (cfg.package) meta;
        }
      else
        cfg.package;

    environment.systemPackages = [ cfg.finalPackage ];
  };

  meta.maintainers = with lib.maintainers; [ greyxp1 ];
}
