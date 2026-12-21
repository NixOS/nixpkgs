{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.espeakup;
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    types
    ;
in
{
  options.services.espeakup = {
    enable = mkEnableOption "the espeakup console screen reader (Speakup with espeak-ng)";

    package = mkPackageOption pkgs "espeakup" { };

    defaultVoice = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "es";
      description = ''
        espeak-ng voice used at startup, as accepted by
        {command}`espeak-ng --voices`. When `null`, espeakup uses the
        espeak-ng default voice.
      '';
    };
  };

  config = mkIf cfg.enable {
    # Load the Speakup software synthesizer driver that espeakup talks to.
    # This replaces the upstream unit's `ExecStartPre=modprobe speakup_soft`,
    # which is cleared below because `modprobe` is not in systemd's search path.
    boot.kernelModules = [ "speakup_soft" ];

    systemd.packages = [ cfg.package ];

    systemd.services.espeakup = {
      # `systemd.packages` ignores the `[Install]` section of upstream units.
      wantedBy = [ "sound.target" ];
      serviceConfig.ExecStartPre = [ "" ];
      # The upstream unit passes `--default-voice=''${default_voice}`.
      environment = mkIf (cfg.defaultVoice != null) {
        default_voice = cfg.defaultVoice;
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ jpavonabian ];
}
