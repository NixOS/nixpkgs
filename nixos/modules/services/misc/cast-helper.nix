{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.cast-helper;
  airPlayPorts = {
    from = 47840;
    to = 47849;
  };
in
{
  options.services.cast-helper = {
    enable = lib.mkEnableOption "cast-helper, casting from this desktop to Chromecast, AirPlay, DLNA and Sonos devices";

    airPlayEnable = lib.mkEnableOption "AirPlay mirroring (through doubletake) and its firewall ports";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.cast-helper.override { withAirPlay = cfg.airPlayEnable; };
      defaultText = lib.literalExpression "pkgs.cast-helper.override { withAirPlay = config.services.cast-helper.airPlayEnable; }";
      description = "The cast-helper package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      cfg.package
    ]
    ++ lib.optional cfg.airPlayEnable pkgs.doubletake;

    # Chromecast and AirPlay devices are found through Avahi.
    services.avahi.enable = true;

    networking.firewall = {
      # The file server that the devices fetch files from.
      allowedTCPPorts = [ 47830 ];
      # Answers to the search for DLNA and Sonos devices.
      allowedUDPPorts = [ 47831 ];
      allowedTCPPortRanges = lib.optional cfg.airPlayEnable airPlayPorts;
      allowedUDPPortRanges = lib.optional cfg.airPlayEnable airPlayPorts;
    };
  };

  meta.maintainers = with lib.maintainers; [ MuntasirSZN ];
}
