{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib.options) mkEnableOption mkPackageOption mkOption;
  inherit (lib.modules) mkIf mkAfter;
  inherit (lib.meta) getExe;
  inherit (lib.types) listOf str;
  inherit (lib.strings) concatStringsSep;

  cfg = config.programs.zoxide;

  cfgFlags = concatStringsSep " " cfg.flags;
  fishInit = pkgs.runCommandLocal "zoxide-init.fish" { } ''
    ${getExe cfg.package} init fish ${cfgFlags} > "$out"
  '';

in
{
  options.programs.zoxide = {
    enable = mkEnableOption "zoxide, a smarter cd command that learns your habits";
    package = mkPackageOption pkgs "zoxide" { };

    enableBashIntegration = mkEnableOption "Bash integration" // {
      default = true;
    };
    enableZshIntegration = mkEnableOption "Zsh integration" // {
      default = true;
    };
    enableFishIntegration = mkEnableOption "Fish integration" // {
      default = true;
    };
    enableXonshIntegration = mkEnableOption "Xonsh integration" // {
      default = true;
    };

    flags = mkOption {
      type = listOf str;
      default = [ ];
      example = [
        "--no-cmd"
        "--cmd j"
      ];
      description = ''
        List of flags for zoxide init
      '';
    };

  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    programs = {
      zsh.interactiveShellInit = mkIf cfg.enableZshIntegration (mkAfter ''
        eval "$(${getExe cfg.package} init zsh ${cfgFlags} )"
      '');
      bash.interactiveShellInit = mkIf cfg.enableBashIntegration (mkAfter ''
        eval "$(${getExe cfg.package} init bash ${cfgFlags} )"
      '');
      fish.interactiveShellInit = mkIf cfg.enableFishIntegration (mkAfter ''
        if set --query _ZO_ECHO; or set --query _ZO_RESOLVE_SYMLINKS
          ${getExe cfg.package} init fish ${cfgFlags} | source
        else
          source ${fishInit}
        end
      '');
      xonsh.config = mkIf cfg.enableXonshIntegration ''
        execx($(${getExe cfg.package} init xonsh ${cfgFlags}), 'exec', __xonsh__.ctx, filename='zoxide')
      '';
    };

  };

  meta.maintainers = with lib.maintainers; [ heisfer ];
}
