{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    getExe
    mapAttrsToList
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    singleton
    ;

  inherit (lib.types) attrsOf str;

  cfg = config.services.bifroest;
  yaml = pkgs.formats.yaml { };
in
{
  options.services.bifroest = {
    enable = mkEnableOption "Engity's Bifröst, a feature-rich SSH server";
    pakckage = mkPackageOption pkgs "bifroest" { };
    settings = mkOption {
      inherit (yaml) type;
      description = "Structured settings for Bifröst. Please see the [configuration reference](https://bifroest.engity.org/reference/configuration/) upstream.";
      default = { };
    };
    tests = mkOption {
      type = attrsOf str;
      description = "Lua tests for Bifröst to be checked before the system is activated. Please see the [testing guide](https://bifroest.engity.org/guides/testing/) upstream.";
      default = { };
    };
  };
  config =
    let
      bifroest = getExe cfg.package;
      configFile = yaml.generate "bifroest.yaml" cfg.settings;
      testDir = pkgs.symlinkJoin {
        name = "bifroest-tests-directory";
        paths = mapAttrsToList (name: code: pkgs.writeText "bifroest-test-${name}" code) cfg.tests;
      };
    in
    mkIf cfg.enable {
      assertions = singleton {
        assertion = cfg.settings != { };
        message = "The Bifröst server has not been configured. Use 'services.bifroest.settings' to define a configuration for the server to use.";
      };

      system.checks = lib.mkIf (cfg.tests != { }) [
        (pkgs.runCommand "bifroest-tests-runner" { } ''
          "${bifroest} test --configuration=${configFile} ${testDir}"
        '')
      ];

      security.pam.services.bifroest = { };

      systemd.services.bifroest = {
        wants = [ "network.target" ];
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        unitConfig = {
          Description = "Bifröst Server";
          Documentation = "https://bifroest.engity.org";
        };
        serviceConfig = {
          ExecStart = "${bifroest} run --configuration=${configFile}";
          Restart = "always";
          Type = "simple";
        };
      };
    };
}
