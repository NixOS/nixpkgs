{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.options) mkEnableOption mkPackageOption;
  inherit (lib.modules) mkIf mkAfter;
  inherit (lib.meta) getExe';

  cfg = config.programs.datalad;
in
{
  options.programs.datalad = {
    enable = mkEnableOption "datalad, a data management and distribution platform";
    package = mkPackageOption pkgs "datalad" { };

    enableBashIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable Bash integration.";
    };
    enableZshIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable Zsh integration.";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    programs = {
      bash.interactiveShellInit = mkIf cfg.enableBashIntegration (mkAfter ''
        source <(${getExe' cfg.package "datalad"} shell-completion)
      '');
      zsh.interactiveShellInit = mkIf cfg.enableZshIntegration (mkAfter ''
        source <(${getExe' cfg.package "datalad"} shell-completion)
      '');
    };
  };

  meta.maintainers = with lib.maintainers; [ sarahec ];
}
