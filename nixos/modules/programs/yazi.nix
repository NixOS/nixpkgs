{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.yazi;

  settingsFormat = pkgs.formats.toml { };

  files = [
    "yazi"
    "theme"
    "keymap"
    "vfs"
  ];

  bashIntegration = ''
    function ${cfg.shellWrapperName}() {
      local tmp cwd yazi_status
      tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
      command yazi "$@" --cwd-file="$tmp"
      yazi_status=$?
      IFS= read -r -d "" cwd < "$tmp" || :
      if [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && [ -d "$cwd" ]; then
        builtin cd -- "$cwd"
      fi
      command rm -f -- "$tmp"
      return "$yazi_status"
    }
  '';
in
{
  options.programs.yazi = {
    enable = lib.mkEnableOption "yazi terminal file manager";

    package = lib.mkPackageOption pkgs "yazi" { };

    settings = lib.mkOption {
      type =
        with lib.types;
        submodule {
          options = lib.genAttrs files (
            name:
            lib.mkOption {
              inherit (settingsFormat) type;
              default = { };
              description = ''
                Configuration included in `${name}.toml`.

                See <https://yazi-rs.github.io/docs/configuration/${name}/> for documentation.
              '';
            }
          );
        };
      default = { };
      description = ''
        Configuration included in `$YAZI_CONFIG_HOME`.
      '';
    };

    initLua = lib.mkOption {
      type = with lib.types; nullOr path;
      default = null;
      description = ''
        The init.lua for Yazi itself.
      '';
      example = lib.literalExpression "./init.lua";
    };

    plugins = lib.mkOption {
      type =
        with lib.types;
        attrsOf (oneOf [
          path
          package
        ]);
      default = { };
      description = ''
        Lua plugins.

        See <https://yazi-rs.github.io/docs/plugins/overview/> for documentation.
      '';
      example = lib.literalExpression ''
        {
          foo = ./foo;
          inherit (pkgs.yaziPlugins) bar;
        }
      '';
    };

    flavors = lib.mkOption {
      type =
        with lib.types;
        attrsOf (oneOf [
          path
          package
        ]);
      default = { };
      description = ''
        Pre-made themes.

        See <https://yazi-rs.github.io/docs/flavors/overview/> for documentation.
      '';
      example = lib.literalExpression ''
        {
          foo = ./foo;
          inherit (pkgs.yaziPlugins) bar;
        }
      '';
    };

    enableBashIntegration = lib.mkEnableOption "Bash integration for Yazi" // {
      default = true;
    };

    enableFishIntegration = lib.mkEnableOption "Fish integration for Yazi" // {
      default = true;
    };

    enableZshIntegration = lib.mkEnableOption "Zsh integration for Yazi" // {
      default = true;
    };

    shellWrapperName = lib.mkOption {
      type = lib.types.str;
      default = "y";
      example = "yy";
      description = ''
        Name of the shell function that changes directory when Yazi exits.
      '';
    };

  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      (cfg.package.override {
        inherit (cfg)
          settings
          initLua
          plugins
          flavors
          ;
      })
    ];

    programs = {
      bash.interactiveShellInit = lib.mkIf cfg.enableBashIntegration bashIntegration;
      zsh.interactiveShellInit = lib.mkIf cfg.enableZshIntegration bashIntegration;
      fish.shellFunctions.${cfg.shellWrapperName} = lib.mkIf cfg.enableFishIntegration {
        modifiers.wraps = "yazi";
        body = ''
          set -l tmp (mktemp -t yazi-cwd.XXXXXX); or return
          command yazi $argv --cwd-file="$tmp"
          set -l yazi_status $status
          set -l cwd
          if read -z cwd < "$tmp"; and test "$cwd" != "$PWD"; and test -d "$cwd"
            builtin cd -- "$cwd"
          end
          command rm -f -- "$tmp"
          return $yazi_status
        '';
      };
    };
  };

  meta = {
    maintainers = with lib.maintainers; [
      linsui
      ryan4yin
    ];
  };
}
