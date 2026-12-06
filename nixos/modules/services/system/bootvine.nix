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

  configArguments = lib.optionals (cfg.settings != { }) [
    "--config"
    configFile
  ];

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

  # Draws on its own virtual terminal and switches the console to it.
  terminalConsoleService = execStart: {
    serviceConfig = {
      Type = "simple";
      ExecStart = execStart;
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal";
      TTYPath = "/dev/tty12";
      TTYReset = true;
      TTYVTDisallocate = false;
    };
  };

  kmsconConsoleService = bootvineArguments: {
    unitConfig.SurviveFinalKillSignal = true;
    environment = {
      BOOTVINE_TERMINAL_FONT = kmsconFontName;
      COLORTERM = "truecolor";
      DBUS_SYSTEM_BUS_ADDRESS = "null";
      FONTCONFIG_FILE = kmsconFontsConf;
      BOOTVINE_FONTCONFIG_LIBRARY = "${lib.getLib pkgs.fontconfig}/lib/libfontconfig.so.1";
      XKB_CONFIG_ROOT = xkbDirectory;
    };
    serviceConfig = {
      Type = "simple";
      ExecStart =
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
        );
      StandardInput = "null";
      StandardOutput = "journal";
      StandardError = "journal";
    };
  };

  kmsconBootService =
    systemctl:
    lib.mkMerge [
      (kmsconConsoleService configArguments)
      {
        after = [
          "systemd-udevd.service"
          "systemd-udev-trigger.service"
          "systemd-ask-password-console.path"
        ];
        serviceConfig = {
          ExecStartPre = "-${systemctl} --no-block stop systemd-ask-password-console.path systemd-ask-password-console.service";
          ExecStopPost = "-${systemctl} --no-block start systemd-ask-password-console.path";
        };
      }
    ];

  bootService =
    systemctl:
    lib.mkMerge [
      (
        if cfg.kmscon.enable then
          kmsconBootService systemctl
        else
          # bootvine starts in the initrd and keeps running in the real root.
          # When leaving the initrd, systemd kills all remaining processes except
          # those whose argv[0] starts with `@`. `ExecStart=@<path> <argv0> ...`
          # is how systemd sets argv[0], so this runs bootvine as `@bootvine`.
          terminalConsoleService (
            "@${bootvineExe} " + utils.escapeSystemdExecArgs ([ "@bootvine" ] ++ configArguments)
          )
      )
      {
        description = "Live dependency tree of boot jobs";
        wantedBy = [ "sysinit.target" ];
        before = [
          "display-manager.service"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig = {
          DefaultDependencies = false;
          IgnoreOnIsolate = true;
        };
      }
    ];

  shutdownService = lib.mkMerge [
    (
      if cfg.kmscon.enable then
        kmsconConsoleService ([ "--shutdown" ] ++ configArguments)
      else
        terminalConsoleService (
          utils.escapeSystemdExecArgs (
            [
              bootvineExe
              "--shutdown"
            ]
            ++ configArguments
          )
        )
    )
    {
      description = "Live dependency tree of shutdown jobs";
      wantedBy = [ "shutdown.target" ];
      before = [ "shutdown.target" ];
      after = [
        "bootvine.service"
        "display-manager.service"
      ];
      unitConfig.DefaultDependencies = false;
    }
  ];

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
        console-palette.running = "light-yellow";
        timing.keep-final-frame-for = "500ms";
      };
      description = ''
        Configuration for bootvine. `bootvine defaults --format nix` prints
        every key with its default. The build fails if `bootvine check`
        rejects the result (disabled if cfg.package is non-default and
        cross-compiling).
      '';
    };

    kmscon.enable =
      lib.mkEnableOption ''
        running bootvine inside kmscon, in the initrd, in stage 2 and for
        shutdown, so it draws with an anti-aliased TrueType font instead of the
        kernel's bitmap console font. The "Mono" variant of a Nerd Font adds
        icons.

        kmscon's package, font name and keyboard layout come from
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
        systemd.services = {
          bootvine = bootService stageTwoSystemctl;
          bootvine-shutdown = shutdownService;
        };

        boot.initrd.systemd = {
          storePaths = [ bootvineExe ] ++ lib.optional (cfg.settings != { }) configFile;

          services = {
            bootvine = bootService initrdSystemctl;

            systemd-hibernate-resume = {
              after = [ "systemd-vconsole-setup.service" ];
              serviceConfig = {
                ExecStartPre = "-${bootvineExe} open-resume-console";
                ExecStopPost = "-${bootvineExe} close-resume-console";
              };
            };
          };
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

        boot.initrd.kernelModules = [ "evdev" ];

        boot.initrd.systemd.storePaths = [
          kmscon.package
          kmsconConfigDirectory
          kmsconFontsConf
          kmsconFontFiles
          (lib.getLib pkgs.fontconfig)
          xkbDirectory
          initrdSystemctl
        ];
      })
    ]
  );

  meta.maintainers = with lib.maintainers; [
    tfc
    wvhulle
  ];
}
