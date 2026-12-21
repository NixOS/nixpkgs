{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  cfg = config.programs.nixbit;

  # QSettings treats unquoted commas as list separators and leading @ as a type marker.
  quoteIniString =
    value:
    let
      escaped = lib.replaceStrings [ "\\" "\"" "\n" "\r" "\t" ] [ "\\\\" "\\\"" "\\n" "\\r" "\\t" ] value;
    in
    ''"${lib.optionalString (lib.hasPrefix "@" value) "@"}${escaped}"'';
in
{
  options.programs.nixbit = {
    enable = mkEnableOption "Nixbit configuration";

    package = mkOption {
      type = types.package;
      default =
        if cfg.enableEmbeddedTerminal then pkgs.nixbit else pkgs.nixbit.override { withKwi = false; };
      defaultText = literalExpression ''
        if config.programs.nixbit.enableEmbeddedTerminal then
          pkgs.nixbit
        else
          pkgs.nixbit.override { withKwi = false; }
      '';
      description = "The Nixbit package to use.";
    };

    enableEmbeddedTerminal = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to include the Ghostty-powered Kwi embedded terminal in the default Nixbit package.";
    };

    repository = mkOption {
      type = types.str;
      description = "Git repository URL for Nixbit";
    };

    forceAutostart = mkEnableOption "" // {
      description = "Force creation of autostart desktop entry when application starts";
    };

    useNh = mkOption {
      type = types.nullOr types.bool;
      default = null;
      description = ''
        Whether to use {command}`nh` for building, switching, and booting in the
        embedded terminal. Requires the embedded terminal and {command}`nh` on
        the user's {env}`PATH`. When set, users cannot change this setting in
        Nixbit. If `null`, users can choose in the application settings.
      '';
    };

    notificationCommand = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = ''notify-send Nixbit "$(cat)"'';
      description = ''
        Shell command that receives build, switch, and boot notification text on
        standard input. An empty string disables notifications. When set, users
        cannot change the command in Nixbit. If `null`, users can choose the
        command in the application settings.
      '';
    };
  };

  config = mkIf cfg.enable {
    environment = {
      systemPackages = [ cfg.package ];

      etc."nixbit.conf".text =
        lib.optionalString (cfg.repository != "") ''
          [Repository]
          Url = ${quoteIniString cfg.repository}
        ''
        + ''
          [Autostart]
          Force = ${lib.boolToString cfg.forceAutostart}
        ''
        + lib.optionalString (cfg.useNh != null) ''
          [General]
          UseNh = ${lib.boolToString cfg.useNh}
        ''
        + lib.optionalString (cfg.notificationCommand != null) ''
          [Notifications]
          Command = ${quoteIniString cfg.notificationCommand}
        '';
    };
  };
}
