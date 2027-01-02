{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.bootvine;

  bootvineExe = lib.getExe cfg.package;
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

  kmscon = config.services.kmscon;
  kmsconFontName = kmscon.config.font-name or "monospace";
  xkbDirectory = config.services.xserver.xkb.dir;

  kmsconConfigDirectory = pkgs.writeTextDir "kmscon.conf" (
    lib.generators.toKeyValue
      {
        mkKeyValue =
          setting: value:
          if lib.isBool value then
            lib.optionalString (!value) "no-" + setting
          else
            "${setting}=${toString value}";
      }
      (
        lib.optionalAttrs kmscon.useXkbConfig (
          lib.filterAttrs (_: value: value != "") {
            xkb-layout = config.services.xserver.xkb.layout;
            xkb-model = config.services.xserver.xkb.model;
            xkb-options = config.services.xserver.xkb.options;
            xkb-variant = config.services.xserver.xkb.variant;
          }
        )
        // lib.filterAttrs (_: value: value != null) kmscon.config
        // {
          hwaccel = false;
          libseat = false;
        }
      )
  );

  kmsconFontFiles =
    pkgs.runCommand "bootvine-kmscon-fonts"
      {
        BOOTVINE_FONTCONFIG_LIBRARY = "${lib.getLib pkgs.buildPackages.fontconfig}/lib/libfontconfig.so.1";
        FONTCONFIG_FILE = pkgs.makeFontsConf {
          fontDirectories = config.fonts.packages;
          impureFontDirectories = [ ];
          includes = [ "${config.environment.etc.fonts.source}/conf.d" ];
        };
      }
      ''
        export XDG_CACHE_HOME=$TMPDIR
        ${lib.getExe buildPlatformBootvine} copy-font-files ${lib.escapeShellArg kmsconFontName} $out
      '';

  kmsconFontsConf = pkgs.makeFontsConf {
    fontDirectories = [ kmsconFontFiles ];
    impureFontDirectories = [ ];
    includes = [ ];
  };

  kmsconConsoleService = bootvineArguments: {
    unitConfig.SurviveFinalKillSignal = true;
    environment = {
      BOOTVINE_TERMINAL_FONT = kmsconFontName;
      DBUS_SYSTEM_BUS_ADDRESS = "null";
      FONTCONFIG_FILE = "${kmsconFontsConf}";
      BOOTVINE_FONTCONFIG_LIBRARY = "${lib.getLib pkgs.fontconfig}/lib/libfontconfig.so.1";
      XKB_CONFIG_ROOT = xkbDirectory;
    };
    serviceConfig = {
      ExecStart = [
        ""
        (
          "@${lib.getExe kmscon.package} "
          + utils.escapeSystemdExecArgs (
            [
              "@kmscon"
              "--configdir=${kmsconConfigDirectory}"
              "--vt=12"
              "--switchvt"
              "--oneshot"
              "--no-issue"
              "--no-reset-env"
              "--no-mouse"
              "--login"
              "--"
              bootvineExe
            ]
            ++ bootvineArguments
          )
        )
      ];
      StandardInput = "null";
      StandardOutput = "journal";
    };
  };

  kmsconBootService =
    systemctl:
    lib.recursiveUpdate (kmsconConsoleService [ ]) {
      after = [
        "systemd-udevd.service"
        "systemd-udev-trigger.service"
        "systemd-ask-password-console.path"
      ];
      serviceConfig = {
        ExecStartPre = "-${systemctl} --no-block stop systemd-ask-password-console.path systemd-ask-password-console.service";
        ExecStopPost = "-${systemctl} --no-block start systemd-ask-password-console.path";
      };
    };

  stageTwoSystemctl = lib.getExe' config.systemd.package "systemctl";
  initrdSystemctl = lib.getExe' config.boot.initrd.systemd.package "systemctl";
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
        prints every key with its default. The build fails if `bootvine check`
        rejects the result (disabled if config.services.bootvine.package is
        non-default and cross-compiling).
      '';
    };

    kmscon.enable =
      lib.mkEnableOption ''
        running bootvine inside kmscon, in the initrd, in stage 2 and for
        shutdown, so it draws with an anti-aliased TrueType font instead of the
        kernel's bitmap console font. The "Mono" variant of a Nerd Font adds
        icons.

        kmscon's package, font name, palette and keyboard layout come from
        {option}`services.kmscon`, and the font from {option}`fonts.packages`.
        Only the regular and bold files of that font go into the initrd, along
        with kmscon and its libraries, which add tens of megabytes
      ''
      // {
        default = config.services.kmscon.enable;
        defaultText = lib.literalExpression "config.services.kmscon.enable";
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
      (lib.mkIf cfg.kmscon.enable {
        assertions = [
          {
            assertion = config.fonts.fontconfig.enable;
            message = "services.bootvine.kmscon.enable needs fonts.fontconfig.enable to find kmscon's font.";
          }
          {
            assertion = buildPlatformBootvine != null;
            message = "services.bootvine.kmscon.enable needs a services.bootvine.package that the build platform can run, to pick kmscon's font files.";
          }
        ];

        systemd.services = {
          bootvine = kmsconBootService stageTwoSystemctl;
          bootvine-shutdown = kmsconConsoleService [ "--shutdown" ];
        };

        boot.initrd.kernelModules = [ "evdev" ];

        boot.initrd.systemd = {
          storePaths = [
            kmscon.package
            kmsconConfigDirectory
            kmsconFontsConf
            kmsconFontFiles
            (lib.getLib pkgs.fontconfig)
            xkbDirectory
          ];
          services.bootvine = kmsconBootService initrdSystemctl;
        };
      })
    ]
  );

  meta.maintainers = with lib.maintainers; [
    tfc
    wvhulle
  ];
}
