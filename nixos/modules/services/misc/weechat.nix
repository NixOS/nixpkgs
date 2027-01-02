{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.weechat;
in
{
  options.services.weechat = {
    enable = lib.mkEnableOption "weechat";

    package = lib.mkPackageOption pkgs "weechat" { };

    root = lib.mkOption {
      description = "Weechat state directory.";
      type = lib.types.path;
      default = "/var/lib/weechat";
    };

    terminal = lib.mkOption {
      description = "Which terminal multiplexer to use for weechat.";
      default = "screen";
      type = lib.types.enum [
        "screen"
        "tmux"
      ];
    };

    sessionName = lib.mkOption {
      description = "Name of the `screen` or `tmux` session for weechat.";
      default = "weechat";
      type = lib.types.str;
    };

    binary = lib.mkOption {
      type = lib.types.path;
      description = "Binary to execute.";
      default =
        if (!cfg.headless) then "${cfg.package}/bin/weechat" else "${cfg.package}/bin/weechat-headless";
      defaultText = lib.literalExpression ''"''${cfg.package}/bin/weechat"'';
      example = lib.literalExpression ''"''${cfg.package}/bin/weechat-headless"'';
    };

    headless = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Allows specifying if weechat should run in TUI or headless mode.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    users = {
      groups.weechat = { };
      users.weechat = {
        createHome = true;
        group = "weechat";
        home = cfg.root;
        isSystemUser = true;
      };
    };

    systemd.tmpfiles.settings."weechat" = {
      "${cfg.root}" = lib.mkIf (cfg.root != "/var/lib/weechat") {
        d = {
          user = "weechat";
          group = "weechat";
          mode = "750";
        };
      };
    };

    systemd.services.weechat = {
      serviceConfig = {
        Type = "simple";
        User = "weechat";
        Group = "weechat";
        ExecStart = lib.mkIf (cfg.headless) "${cfg.binary} --dir ${cfg.root} --stdout";
        StateDirectory = lib.mkIf (cfg.root == "/var/lib/weechat") "weechat";
        StateDirectoryMode = 750;
        RemainAfterExit = "yes";
      };
      script = lib.mkIf (!cfg.headless) (
        lib.mkMerge [
          (lib.mkIf (cfg.terminal == "screen")
            "exec ${config.security.wrapperDir}/screen -Dm -S ${cfg.sessionName} ${cfg.binary} --dir ${cfg.root}"
          )
          (lib.mkIf (cfg.terminal == "tmux")
            "exec ${lib.getExe pkgs.tmux} new-session -d -s ${cfg.sessionName} ${cfg.binary} --dir ${cfg.root}"
          )
        ]
      );
      wantedBy = [ "multi-user.target" ];
      wants = [ "network.target" ];
    };

    security.wrappers.screen = lib.mkIf (!cfg.headless || cfg.terminal == "screen") {
      setuid = true;
      owner = "root";
      group = "root";
      source = "${pkgs.screen}/bin/screen";
    };
  };

  meta.doc = ./weechat.md;
}
