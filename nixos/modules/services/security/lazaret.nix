{
  config,
  lib,
  pkgs,
  ...
}:
let
  lazaretSettings = config.services.lazaret;
  liveTuning = lazaretSettings.liveTuning;
  apiKeyFileSettings = lib.filterAttrs (settingName: keyFilePath: keyFilePath != null) {
    virustotal-key-file = lazaretSettings.apiKeyFiles.virustotal;
    abuse-ch-key-file = lazaretSettings.apiKeyFiles.abuseCh;
  };
  isOutsideStore =
    keyFilePath: lib.hasPrefix "/" keyFilePath && !lib.hasPrefix builtins.storeDir keyFilePath;
  fangfrischUrlhausKeyFile =
    let
      configuredKeyFile = lib.attrByPath [
        "services"
        "clamav"
        "fangfrisch"
        "urlhaus"
        "authKeyFile"
      ] null config;
    in
    if configuredKeyFile != null && isOutsideStore (toString configuredKeyFile) then
      toString configuredKeyFile
    else
      null;
  declaredSecretsByPath =
    let
      secretsWithPaths =
        secretTool: declaredSecrets:
        lib.mapAttrsToList (secretName: secretSettings: {
          inherit secretName secretTool;
          secretPath = toString (secretSettings.path or "");
          secretOwner = secretSettings.owner or "root";
          secretGroup = secretSettings.group or "root";
          secretMode = secretSettings.mode or "0400";
        }) declaredSecrets;
    in
    secretsWithPaths "age.secrets" (lib.attrByPath [ "age" "secrets" ] { } config)
    ++ secretsWithPaths "sops.secrets" (lib.attrByPath [ "sops" "secrets" ] { } config);
  modeLetsOthersRead =
    secretMode:
    let
      modeDigits = lib.stringToCharacters secretMode;
      groupAndOtherDigits = lib.drop (builtins.length modeDigits - 2) modeDigits;
      digitHasReadBit = modeDigit: lib.toInt modeDigit >= 4;
    in
    builtins.any digitHasReadBit groupAndOtherDigits;
  rootOnlySecretWarnings = lib.concatMap (
    keyFilePath:
    map
      (
        declaredSecret:
        "services.lazaret.apiKeyFiles: ${keyFilePath} is the ${declaredSecret.secretTool}.${declaredSecret.secretName} secret, which only root can read, so Lazaret can't use it for online lookups. Set ${declaredSecret.secretTool}.${declaredSecret.secretName}.group = \"users\" and mode = \"0440\", or owner = your user."
      )
      (
        builtins.filter (
          declaredSecret:
          declaredSecret.secretPath == keyFilePath
          && builtins.elem declaredSecret.secretOwner [
            "root"
            "0"
          ]
          && !modeLetsOthersRead declaredSecret.secretMode
        ) declaredSecretsByPath
      )
  ) (builtins.attrValues apiKeyFileSettings);
  clamavSettings = config.services.clamav;
  mergedConfigPath = "/run/lazaret/clamd.conf";

  tunableSettingNames = [
    "OnAccessPrevention"
    "OnAccessExtraScanning"
    "ScanPE"
    "ScanELF"
    "ScanOLE2"
    "ScanPDF"
    "ScanHTML"
    "ScanMail"
    "ScanArchive"
    "ScanSWF"
    "ScanXMLDOCS"
    "ScanHWP3"
    "AlertBrokenExecutables"
    "AlertEncrypted"
    "AlertEncryptedArchive"
    "AlertEncryptedDoc"
    "AlertOLE2Macros"
    "AlertExceedsMax"
    "DetectPUA"
    "HeuristicAlerts"
    "Bytecode"
    "MaxScanTime"
    "MaxRecursion"
    "MaxFiles"
    "MaxDirectoryRecursion"
    "MaxEmbeddedPE"
    "MaxScanSize"
    "MaxFileSize"
    "OnAccessMaxFileSize"
    "PCREMaxFileSize"
    "OnAccessIncludePath"
    "OnAccessExcludePath"
    "ExcludePath"
    "ExcludePUA"
    "OnAccessExcludeRootUID"
    "MaxThreads"
  ];
  liveTuningBind = [ "-${mergedConfigPath}:/etc/clamav/clamd.conf" ];

in
{
  options.services.lazaret = {
    enable = lib.mkEnableOption "Lazaret in the background for every graphical user session, so detections raise alerts";
    package = lib.mkPackageOption pkgs "lazaret" { };
    apiKeyFiles = {
      virustotal = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = lib.literalExpression "config.age.secrets.virustotal-key.path";
        description = ''
          Runtime path of a file holding the VirusTotal API key, for example an agenix or
          sops-nix secret owned by the desktop user. Only the path is stored, as a system-wide
          dconf default, never the key. When set, Lazaret uses this file and doesn't offer to
          paste a key.
        '';
      };
      abuseCh = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = fangfrischUrlhausKeyFile;
        defaultText = lib.literalExpression "config.services.clamav.fangfrisch.urlhaus.authKeyFile";
        example = lib.literalExpression "config.age.secrets.abuse-ch-key.path";
        description = ''
          Runtime path of a file holding the abuse.ch Auth-Key used for MalwareBazaar lookups.
          Only the path is stored, never the key. Defaults to the key fangfrisch uses for URLhaus
          signature downloads, which the desktop user must be able to read.
        '';
      };
    };
    liveTuning = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = lazaretSettings.enable && clamavSettings.daemon.enable;
        defaultText = lib.literalExpression "config.services.lazaret.enable && config.services.clamav.daemon.enable";
        description = ''
          Whether Lazaret may change the allowed clamd settings at runtime. Each change asks for
          administrator authorization. Changes are stored outside the Nix configuration, so they
          drift from it until you copy them over or reset them. Changes that reduce protection
          end on their own after `reductionLifetime`.
        '';
      };
      allowedSettings = lib.mkOption {
        type = lib.types.listOf (lib.types.enum tunableSettingNames);
        default = [
          "DetectPUA"
          "HeuristicAlerts"
          "AlertOLE2Macros"
          "AlertEncrypted"
          "ScanArchive"
          "AlertExceedsMax"
        ];
        example = [
          "OnAccessMaxFileSize"
          "OnAccessIncludePath"
        ];
        description = ''
          The clamd settings that may change at runtime. Only settings whose value type Lazaret
          knows can be listed; settings that run commands or change identity, such as VirusEvent
          or User, are never among them.
        '';
      };
      reductionLifetime = lib.mkOption {
        type = lib.types.ints.positive;
        default = 86400;
        description = "Seconds after which a runtime change that reduces protection ends on its own.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf lazaretSettings.enable {
      services.clamav.daemon.enable = lib.mkDefault true;
      services.clamav.updater.enable = lib.mkDefault true;
      environment.systemPackages = [ lazaretSettings.package ];
      systemd.packages = [ lazaretSettings.package ];
      systemd.user.services.lazaret = {
        wantedBy = [ "graphical-session.target" ];
        path = [ "/run/current-system/sw" ];
      };
    })
    (lib.mkIf (apiKeyFileSettings != { }) {
      assertions = lib.mapAttrsToList (settingName: keyFilePath: {
        assertion = isOutsideStore keyFilePath;
        message = "services.lazaret.apiKeyFiles: ${keyFilePath} must be an absolute path outside the Nix store, so the key never ends up in it";
      }) apiKeyFileSettings;
      warnings = rootOnlySecretWarnings;
      programs.dconf = {
        enable = true;
        profiles.user.databases = [
          { settings."page/codeberg/wvhulle/Lazaret" = apiKeyFileSettings; }
        ];
      };
    })
    (lib.mkIf liveTuning.enable {
      assertions = [
        {
          assertion = clamavSettings.daemon.enable;
          message = "services.lazaret.liveTuning needs services.clamav.daemon.enable";
        }
      ];

      environment.etc."lazaret/tunable-settings".text = lib.concatLines liveTuning.allowedSettings;
      environment.etc."lazaret/reduction-lifetime".text = toString liveTuning.reductionLifetime;
      environment.systemPackages = [ lazaretSettings.package ];
      services.dbus.packages = [ lazaretSettings.package ];
      security.polkit.enable = true;

      systemd.tmpfiles.rules = [ "d /var/lib/lazaret 0755 root root -" ];

      systemd.packages = [ lazaretSettings.package ];
      systemd.services.lazaret-settings-merge.requiredBy = [
        "clamav-daemon.service"
      ]
      ++ lib.optional clamavSettings.clamonacc.enable "clamav-clamonacc.service";
      systemd.timers.lazaret-reduction-expiry.wantedBy = [ "timers.target" ];

      systemd.services.clamav-daemon.serviceConfig = {
        BindReadOnlyPaths = liveTuningBind;
        RuntimeDirectoryPreserve = true;
      };
      systemd.services.clamav-clamonacc.serviceConfig.BindReadOnlyPaths =
        lib.mkIf clamavSettings.clamonacc.enable liveTuningBind;
    })
  ];

  meta.maintainers = with lib.maintainers; [ wvhulle ];
}
