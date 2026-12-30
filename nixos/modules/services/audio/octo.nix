{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.octo;
  shimDir = "${cfg.stateDir}/octo-yt-dlp-shim";
  shimBin = "${shimDir}/bin/yt-dlp";
  fonts = pkgs.symlinkJoin {
    name = "octo-fonts";
    paths = with pkgs; [
      dejavu_fonts
      noto-fonts
      noto-fonts-cjk-sans
    ];
  };

  toValue = v: if lib.isBool v then lib.boolToString v else toString v;

  settingsToEnv =
    prefix: value:
    lib.concatMap (
      name:
      let
        v = value.${name};
        key = "${prefix}${name}";
      in
      if lib.isAttrs v then
        settingsToEnv "${key}__" v
      else if lib.isList v then
        lib.imap0 (i: x: "${key}__${toString i}=${toValue x}") v
      else
        [ "${key}=${toValue v}" ]
    ) (lib.attrNames value);
in
{
  options.services.octo = {
    enable = lib.mkEnableOption "Octo music server";

    package = lib.mkPackageOption pkgs "octo" { };

    ytDlpShimPackage = lib.mkPackageOption pkgs "octo-yt-dlp-shim" { };

    musicDir = lib.mkOption {
      type = lib.types.path;
      description = "Directory holding the music library and receiving downloads.";
    };

    stateDir = lib.mkOption {
      type = lib.types.path;
      default = "/var/lib/octo";
      description = "Directory for Octo settings, databases, caches and the yt-dlp shim state.";
    };

    user = lib.mkOption {
      type = lib.types.str;
      default = "octo";
      description = "User under which Octo and its yt-dlp shim run.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "octo";
      description = "Group under which Octo and its yt-dlp shim run.";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 5274;
      description = "TCP port Octo listens on (localhost).";
    };

    shimPort = lib.mkOption {
      type = lib.types.port;
      default = 5275;
      description = "TCP port the yt-dlp shim listens on (localhost).";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the Octo TCP port in the firewall.";
    };

    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Environment file for secret settings, such as API keys.";
    };

    settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = ''
        Nested Octo settings, passed as Section__Key environment variables.
        Values set here override the compiled-in defaults but can be changed in the dashboard,
        which saves settings.json at a higher precedence.
      '';
      example = lib.literalExpression ''
        {
          Subsonic.DownloadOnStar = false;
          Family.TrustedProxies = [ "127.0.0.1" "::1" "192.168.1.0/24" ];
        }
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${cfg.user} = {
      isSystemUser = true;
      group = cfg.group;
    };
    users.groups.${cfg.group} = { };

    systemd.tmpfiles.rules = [
      "d ${cfg.stateDir} 0750 ${cfg.user} ${cfg.group} -"
      "d ${cfg.musicDir} 0755 ${cfg.user} ${cfg.group} -"
      "d ${shimDir} 0750 ${cfg.user} ${cfg.group} -"
      "d ${shimDir}/bin 0750 ${cfg.user} ${cfg.group} -"
      "d ${shimDir}/cache 0750 ${cfg.user} ${cfg.group} -"
      "L+ ${cfg.stateDir}/.fonts - - - - ${fonts}/share/fonts"
    ];

    networking.firewall = lib.mkIf cfg.openFirewall {
      allowedTCPPorts = [ cfg.port ];
    };

    systemd.services.octo-yt-dlp-shim = {
      description = "Octo yt-dlp shim";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;

        # The shim self-updates yt-dlp, so it needs a writable copy outside the store.
        ExecStartPre = ''
          ${pkgs.coreutils}/bin/cp -n ${lib.getExe pkgs.yt-dlp} ${shimBin}
        '';
        ExecStart = ''
          ${lib.getExe cfg.ytDlpShimPackage} -b 127.0.0.1:${toString cfg.shimPort} app:app
        '';
        Environment = [
          "YTDLP_DIST_PATH=${shimBin}"
          "YTDLP_PATH=${shimBin}"
          "DOWNLOAD_ROOT=${cfg.musicDir}"
          "META_DB_PATH=${shimDir}/meta.db"
          "XDG_CACHE_HOME=${shimDir}/cache"
        ];
        Restart = "on-failure";
        RestartSec = 5;
      };
    };

    systemd.services.octo = {
      description = "Octo music server";
      wantedBy = [ "multi-user.target" ];
      wants = [
        "network-online.target"
        "octo-yt-dlp-shim.service"
      ];
      after = [
        "network-online.target"
        "octo-yt-dlp-shim.service"
      ];

      path = with pkgs; [
        chromaprint
        ffmpeg
      ];

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.stateDir;
        ExecStart = "${lib.getExe cfg.package}";
        Environment = [
          "HOME=${cfg.stateDir}"
          "ASPNETCORE_URLS=http://127.0.0.1:${toString cfg.port}"
          "OCTO_SETTINGS_PATH=${cfg.stateDir}/settings.json"
          "OCTO_WWWROOT=${cfg.package}/share/octo/wwwroot"
          "OCTO_ASSETS=${cfg.package}/share/octo/Assets"
          "GLIBC_TUNABLES=glibc.malloc.mmap_threshold=131072"
          "SSL_CERT_FILE=${config.security.pki.caBundle}"
          "Server__Mode=Octo"
          "Library__DownloadPath=${cfg.musicDir}"
          "YouTube__ShimUrl=http://127.0.0.1:${toString cfg.shimPort}"
          "Family__TrustedProxies__0=127.0.0.1"
          "Family__TrustedProxies__1=::1"
          "Soulseek__Enabled=false"
          "Subsonic__DownloadSource=YouTube"
          "RadioSources__SoundsAlike=false"
          "Updates__Check=false"
        ]
        ++ settingsToEnv "" cfg.settings;
        EnvironmentFile = lib.mkIf (cfg.environmentFile != null) cfg.environmentFile;
        Restart = "always";
        RestartSec = 5;
        RestartPreventExitStatus = 78;
      };
    };
  };
}
