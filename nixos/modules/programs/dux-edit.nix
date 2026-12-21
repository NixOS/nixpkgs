{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.dux-edit;
  plugins = lib.filterAttrs (_: plugin: plugin.enable) cfg.plugins;
in
{
  options.programs.dux-edit = {
    enable = lib.mkEnableOption "Dux Edit, a text and document editor for Wayland";

    package = lib.mkPackageOption pkgs "dux-edit" { };

    plugins = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Whether to install this plugin system-wide.";
            };

            src = lib.mkOption {
              type = lib.types.path;
              description = "Package or directory containing the plugin's `plugin.json` manifest and QML files.";
            };
          };
        }
      );
      default = { };
      example = lib.literalExpression ''
        {
          DuxForge.src = pkgs.fetchFromGitHub {
            owner = "duxlabs-dev";
            repo = "dux-plugins";
            rev = "8721d2b15303006a670d24ea4f92d50bf601260c";
            hash = "sha256-Dt9dlYWm8hUNk3sjxQwHkD8UAAuJ5HXRviXrUtyhgW4=";
          } + "/DuxForge";
        }
      '';
      description = ''
        Dux Edit plugins to install for all users.
        Use a single directory name for each plugin under `/etc/xdg/dux/edit/plugins`.
        Only install plugins from trusted sources. Plugins can run commands as the user.
        Users activate plugins in Dux Edit's Plugins settings.
        A user-installed plugin takes precedence over a system plugin with the same ID.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = lib.mapAttrsToList (name: _: {
      assertion =
        !builtins.elem name [
          ""
          "."
          ".."
        ]
        && !lib.hasInfix "/" name;
      message = "programs.dux-edit.plugins: ${builtins.toJSON name} must be a single directory name.";
    }) plugins;

    environment.systemPackages = [ cfg.package ];

    environment.etc = lib.mapAttrs' (
      name: plugin: lib.nameValuePair "xdg/dux/edit/plugins/${name}" { source = plugin.src; }
    ) plugins;
  };

  meta.teams = [ lib.teams.duxlabs ];
}
