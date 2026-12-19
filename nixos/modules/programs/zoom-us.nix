{
  config,
  lib,
  pkgs,
  ...
}:

{
  meta = { inherit (pkgs.zoom-us.meta) maintainers; };

  options.programs.zoom-us = {
    enable = lib.mkEnableOption "zoom.us video conferencing application";
    package = lib.mkPackageOption pkgs "zoom-us" { };
  };

  config.environment.systemPackages = lib.mkIf config.programs.zoom-us.enable [
    (
      # The pattern here is to use the already-overridden value, or provide a default based on the
      # configuration elsewhere.
      config.programs.zoom-us.package.override (prev: {
        # Support pulseaudio if it's enabled on the system.
        pulseaudioSupport =
          prev.pulseaudioSupport or (
            config.services.pulseaudio.enable
            || (config.services.pipewire.enable && config.services.pipewire.pulse.enable)
          );

        # Unlike per-desktop flags, this honors overrides such as `programs.hyprland.portalPackage`.
        targetPkgs =
          prev.targetPkgs or (
            pkgs:
            lib.optionals config.xdg.portal.enable (
              [ config.xdg.portal.package ] ++ config.xdg.portal.extraPortals
            )
          );
      })
    )
  ];
}
