{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.bootvine;

  settingsFormat = pkgs.formats.toml { };
  hasSettings = cfg.settings != { };

  buildPlatformBootvine =
    if cfg.package == pkgs.bootvine then
      pkgs.buildPackages.bootvine # works in cross-compilation scenarios
    else if pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform then
      cfg.package # only works in non-cross-compilation scenarios
    else
      null;

  configFile =
    let
      uncheckedConfigFile = settingsFormat.generate "bootvine-unchecked.toml" cfg.settings;
    in
    if buildPlatformBootvine != null then
      pkgs.runCommand "bootvine.toml" { } ''
        ${lib.getExe buildPlatformBootvine} check ${uncheckedConfigFile}
        cp ${uncheckedConfigFile} $out
      ''
    else
      uncheckedConfigFile;

in
{
  options.services.bootvine = {
    enable = lib.mkEnableOption ''
      bootvine, a live dependency tree of systemd jobs on the boot console,
      similar to nix-output-monitor for nix builds.
      It starts in the initrd and survives the switch to the real root. It
      hands the console back once the display manager switches to its
      terminal or the default target is reached, and comes back for shutdown
      until systemd hands over to systemd-shutdown
    '';

    package = lib.mkPackageOption pkgs "bootvine" { };

    settings = lib.mkOption {
      inherit (settingsFormat) type;
      default = { };
      example = {
        colors.tree.running-marker = 11;
        timing.keep-final-frame-for = "500ms";
      };
      description = ''
        Written to {file}`/etc/bootvine.toml`, in the real root and the
        initrd. Colours are indices into the palette of the terminal that
        bootvine draws on. `nix run nixpkgs#bootvine -- defaults --format nix`
        prints every key with its default. The build fails if `bootvine check` rejects the
        result (disabled if cfg.package is non-default and cross-compiling).
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.etc."bootvine.toml" = lib.mkIf hasSettings { source = configFile; };

        boot.kernelParams = [ "systemd.show_status=auto" ];

        systemd = {
          packages = [ cfg.package ];
          services.bootvine.wantedBy = [ "sysinit.target" ];
          services.bootvine-shutdown.wantedBy = [ "shutdown.target" ];
        };

        boot.initrd.systemd = {
          packages = [ cfg.package ];
          storePaths = [ (lib.getExe cfg.package) ];
          services.bootvine.wantedBy = [ "sysinit.target" ];
          contents."/etc/bootvine.toml" = lib.mkIf hasSettings { source = configFile; };
        };
      }
    ]
  );

  meta.maintainers = with lib.maintainers; [
    tfc
    wvhulle
  ];
}
