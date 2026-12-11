{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.boot.loader.limine;
  efi = config.boot.loader.efi;
  globalConfig =
    let
      boolToYesNo = value: if value then "yes" else "no";
      option = name: value: lib.optionalString (value != null) "${name}: ${toString value}\n";
      boolOption = name: value: "${name}: ${boolToYesNo value}\n";
      inherit (cfg) style;
      inherit (style) interface graphicalTerminal;
    in
    lib.concatStrings [
      (lib.optionalString (cfg.extraConfig != "") "${lib.removeSuffix "\n" cfg.extraConfig}\n\n")
      (option "timeout" (if config.boot.loader.timeout == null then "no" else config.boot.loader.timeout))
      (boolOption "editor_enabled" cfg.enableEditor)
      (boolOption "hash_mismatch_panic" cfg.panicOnChecksumMismatch)
      (boolOption "graphics" graphicalTerminal.enable)
      "default_entry: 1\n"
      (option "wallpaper_style" style.wallpaperStyle)
      (option "backdrop" style.backdrop)
      (option "interface_resolution" interface.resolution)
      (option "interface_branding" interface.branding)
      (option "interface_branding_colour" interface.brandingColor)
      (option "interface_help_colour" interface.helpColor)
      (option "interface_help_colour_bright" interface.helpColorBright)
      (boolOption "interface_help_hidden" interface.helpHidden)
      (lib.optionalString graphicalTerminal.enable (
        lib.concatStrings [
          (option "term_font_scale" graphicalTerminal.font.scale)
          (option "term_font_spacing" graphicalTerminal.font.spacing)
          (option "term_palette" graphicalTerminal.palette)
          (option "term_palette_bright" graphicalTerminal.brightPalette)
          (option "term_foreground" graphicalTerminal.foreground)
          (option "term_background" graphicalTerminal.background)
          (option "term_foreground_bright" graphicalTerminal.brightForeground)
          (option "term_background_bright" graphicalTerminal.brightBackground)
          (option "term_margin" graphicalTerminal.margin)
          (option "term_margin_gradient" graphicalTerminal.marginGradient)
        ]
      ))
    ];
  limineInstallConfig = pkgs.writeText "limine-install.json" (
    builtins.toJSON {
      inherit (config.system.nixos) distroName;
      inherit globalConfig;
      inherit (cfg.style) wallpapers;
      nixPath = if cfg.enableNg then null else config.nix.package;
      efiBootMgrPath =
        if cfg.efiSupport && efi.canTouchEfiVariables && !cfg.efiInstallAsRemovable then
          pkgs.efibootmgr
        else
          null;
      liminePath = cfg.package;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      inherit (builtins) storeDir;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      inherit (builtins) storeDir;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      efiMountPoint = efi.efiSysMountPoint;
      fileSystems = config.fileSystems;
      luksDevices = builtins.attrNames config.boot.initrd.luks.devices;
      canTouchEfiVariables = efi.canTouchEfiVariables;
      efiSupport = cfg.efiSupport;
      efiRemovable = cfg.efiInstallAsRemovable;
      efiBootFile =
        if cfg.efiSupport then "BOOT${lib.toUpper pkgs.stdenv.hostPlatform.efiArch}.EFI" else null;
      secureBoot = cfg.secureBoot // {
        sbctl = if cfg.secureBoot.enable then cfg.secureBoot.sbctl else null;
      };
      biosSupport = cfg.biosSupport;
      biosDevice = cfg.biosDevice;
      partitionIndex = cfg.partitionIndex;
      force = cfg.force;
      enrollConfig = cfg.enrollConfig;
      resolution = cfg.resolution;
      maxGenerations = if cfg.maxGenerations == null then 0 else cfg.maxGenerations;
      hostArchitecture = pkgs.stdenv.hostPlatform.parsed.cpu;
      extraEntries = cfg.extraEntries;
      additionalFiles = cfg.additionalFiles;
      validateChecksums = cfg.validateChecksums;
    }
  );
  defaultWallpaper = pkgs.nixos-artwork.wallpapers.simple-dark-gray-bootloader.gnomeFilePath;
in
{
  meta = {
    inherit (pkgs.limine.meta) maintainers;
  };

  imports = [
    (lib.mkRenamedOptionModule
      [ "boot" "loader" "limine" "forceMbr" ]
      [ "boot" "loader" "limine" "force" ]
    )
  ];

  options.boot.loader.limine = {
    enable = lib.mkEnableOption "the Limine Bootloader";
    package = lib.mkPackageOption pkgs "limine" { };

    enableNg = lib.mkEnableOption null // {
      description = ''
        Whether to install Limine with `limine-install-ng`, a Rust rewrite of
        the Python installer that does not need Python at install time.

        The Python installer is deprecated and will be removed once
        `limine-install-ng` becomes the default.
      '';
    };

    enableEditor = lib.mkEnableOption null // {
      description = ''
        Whether to allow editing the boot entries before booting them.
        It is recommended to set this to false, as it allows gaining root
        access by passing `init=/bin/sh` as a kernel parameter.
      '';
    };

    maxGenerations = lib.mkOption {
      default = null;
      example = 50;
      type = lib.types.nullOr lib.types.int;
      description = ''
        Maximum number of latest generations in the boot menu.
        Useful to prevent boot partition of running out of disk space.
        `null` means no limit i.e. all generations that were not
        garbage collected yet.
      '';
    };

    extraConfig = lib.mkOption {
      default = "";
      type = lib.types.lines;
      example = lib.literalExpression ''
        serial: yes
      '';
      description = ''
        A string which is prepended to limine.conf. The config format can be found [here](https://github.com/limine-bootloader/limine/blob/trunk/CONFIG.md).
      '';
    };

    extraEntries = lib.mkOption {
      default = "";
      type = lib.types.lines;
      example = lib.literalExpression ''
        /memtest86
          protocol: chainload
          path: boot():///efi/memtest86/memtest86.efi
      '';
      description = ''
        A string which is appended to the end of limine.conf. The config format can be found [here](https://github.com/limine-bootloader/limine/blob/trunk/CONFIG.md).
      '';
    };

    resolution = lib.mkOption {
      default = null;
      type = lib.types.nullOr lib.types.str;
      example = "1920x1080x32";
      description = ''
        The framebuffer resolution to set when booting Linux entries.
        This controls the GOP mode that Limine sets before handing off to the kernel,
        which affects early boot graphics (e.g., simpledrm, efifb).

        Format: `<width>x<height>` or `<width>x<height>x<bpp>`.
        If bpp is omitted, defaults to 32.

        Note: Refresh rate is not supported because the UEFI GOP protocol only
        defines framebuffer dimensions and pixel format, not display timing.
        Refresh rate is determined later by the GPU driver based on EDID.

        This is distinct from {option}`boot.loader.limine.style.interface.resolution`
        which only affects the Limine bootloader's own menu interface.
      '';
    };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    installDeviceTree = lib.mkOption {
      default = config.hardware.deviceTree.enable && config.hardware.deviceTree.name != null;
      defaultText = lib.literalExpression "config.hardware.deviceTree.enable && config.hardware.deviceTree.name != null";
      type = lib.types.bool;
      description = ''
        Whether to install the devicetree blob specified by
        {option}`hardware.deviceTree.name` and instruct Limine to pass it to
        Linux instead of the one provided by the firmware.

        Limine ignores the devicetree blob when booting Linux on x86.
      '';
    };

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    additionalFiles = lib.mkOption {
      default = { };
      type = lib.types.attrsOf lib.types.path;
      example = lib.literalExpression ''
        { "efi/memtest86/memtest86.efi" = "''${pkgs.memtest86-efi}/BOOTX64.efi"; }
      '';
      description = ''
        A set of files to be copied to {file}`/boot`. Each attribute name denotes the
        destination file name in {file}`/boot`, while the corresponding attribute value
        specifies the source file.
      '';
    };

    validateChecksums = lib.mkEnableOption null // {
      default = true;
      description = ''
        Whether to validate file checksums before booting.
      '';
    };

    panicOnChecksumMismatch = lib.mkEnableOption null // {
      description = ''
        Whether or not checksum validation failure should be a fatal
        error at boot time.
      '';
    };

    efiSupport = lib.mkEnableOption null // {
      default = pkgs.stdenv.hostPlatform.isEfi;
      defaultText = lib.literalExpression "pkgs.stdenv.hostPlatform.isEfi";
      description = ''
        Whether or not to install the limine EFI files.
      '';
    };

    efiInstallAsRemovable = lib.mkEnableOption null // {
      default = !efi.canTouchEfiVariables;
      defaultText = lib.literalExpression "!config.boot.loader.efi.canTouchEfiVariables";
      description = ''
        Whether or not to install the limine EFI files as removable.

        See {option}`boot.loader.grub.efiInstallAsRemovable`
      '';
    };

    biosSupport = lib.mkEnableOption null // {
      default = !cfg.efiSupport && pkgs.stdenv.hostPlatform.isx86;
      defaultText = lib.literalExpression "!config.boot.loader.limine.efiSupport && pkgs.stdenv.hostPlatform.isx86";
      description = ''
        Whether or not to install limine for BIOS.
      '';
    };

    biosDevice = lib.mkOption {
      default = "nodev";
      type = lib.types.str;
      description = ''
        Device to install the BIOS version of limine on.
      '';
    };

    partitionIndex = lib.mkOption {
      default = null;
      type = lib.types.nullOr lib.types.ints.positive;
      description = ''
        The 1-based index of the dedicated partition for limine's second stage.
      '';
    };

    enrollConfig = lib.mkEnableOption null // {
      default = cfg.panicOnChecksumMismatch;
      defaultText = lib.literalExpression "boot.loader.limine.panicOnChecksumMismatch";
      description = ''
        Whether or not to enroll the config.
        Only works on EFI!
      '';
    };

    force = lib.mkEnableOption null // {
      description = ''
        Force installation even if the safety checks fail, use absolutely only if necessary!
      '';
    };

    extraInstallCommands = lib.mkOption {
      default = "";
      type = lib.types.lines;
      description = ''
        Additional shell commands inserted in the bootloader installer
        script after generating menu entries. It can be used to expand
        on extra boot entries that cannot incorporate certain pieces of
        information (such as the resulting `init=` kernel parameter).
      '';
    };

    secureBoot = {
      enable = lib.mkEnableOption null // {
        description = ''
          Whether to use sign the limine binary with sbctl.

          ::: {.note}
          This requires you to already have generated the keys and enrolled them with {command}`sbctl`.

          To create keys use {command}`sbctl create-keys`.

          To enroll them first reset secure boot to "Setup Mode". This is device specific.
          Then enroll them using {command}`sbctl enroll-keys -m -f`.

          You can now rebuild your system with this option enabled.

          Afterwards turn setup mode off and enable secure boot.
          :::
        '';
      };

      autoGenerateKeys = lib.mkEnableOption null // {
        description = "Generate keys automatically when none exists during bootloader installation";
      };

      autoEnrollKeys = {
        enable = lib.mkEnableOption null // {
          description = "Enroll automatically generated keys";
        };
        extraArgs = lib.mkOption {
          default = [
            "--microsoft"
            "--firmware-builtin"
          ];
          type = lib.types.listOf lib.types.str;
          description = "Extra arguments passed to sbctl";
        };
      };

      signAdditionalFiles = {
        enable = lib.mkEnableOption null // {
          default = cfg.secureBoot.enable;
          defaultText = lib.literalExpression "boot.loader.limine.secureBoot.enable";
          description = ''
            Whether to sign the files listed in
            {option}`boot.loader.limine.additionalFiles` with
            {command}`sbctl` `sign` while installing the bootloader.

            Files referenced by {option}`boot.loader.limine.extraEntries` are
            executed by Limine itself and therefore have to be signed for
            Secure Boot to allow booting them.

            Only PE/COFF images can be signed. Files which are not detected as
            such, e.g. firmware modules or other data files, are left untouched
            automatically and do not need to be listed in
            {option}`boot.loader.limine.secureBoot.signAdditionalFiles.skip`.
          '';
        };

        skip = lib.mkOption {
          default = [ ];
          example = lib.literalExpression ''[ "efi/memtest86/memtest86.efi" ]'';
          type = lib.types.listOf lib.types.str;
          description = ''
            Destination paths, relative to {file}`/boot`, of files listed in
            {option}`boot.loader.limine.additionalFiles` which must not be
            signed, even if they are signable PE/COFF images. This is meant for
            files which are already signed by their vendor and should keep
            their original signature.
          '';
        };
      };

      sbctl = lib.mkPackageOption pkgs "sbctl" { };
    };

    style = {
      wallpapers = lib.mkOption {
        default = [ defaultWallpaper ];
        defaultText = lib.literalExpression "[ pkgs.nixos-artwork.wallpapers.simple-dark-gray-bootloader.gnomeFilePath ]";
        type = lib.types.listOf lib.types.path;
        description = ''
          A list of wallpapers.
          If more than one is specified, a random one will be selected at boot.
        '';
      };

      wallpaperStyle = lib.mkOption {
        default = "stretched";
        type = lib.types.enum [
          "centered"
          "stretched"
          "tiled"
        ];
        description = ''
          How the wallpaper should be fit to the screen.
        '';
      };

      backdrop = lib.mkOption {
        default = if (cfg.style.wallpapers == [ defaultWallpaper ]) then "2F302F" else null;
        defaultText = lib.literalMD "`2F302F` for the default wallpaper, `null` otherwise.";
        example = "7EBAE4";
        type = lib.types.nullOr lib.types.str;
        description = ''
          Color to fill the rest of the screen with when wallpaper_style is centered in RRGGBB format.
        '';
      };

      interface = {
        resolution = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            The resolution of the interface.
          '';
        };

        branding = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            The title at the top of the screen.
          '';
        };

        brandingColor = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Color of the title at the top of the screen in RRGGBB format (Limine defaults to #00AAAA (cyan)).
          '';
        };

        helpColor = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Color of the help text displayed beside keybinds in RRGGBB format (Limine defaults to #00AA00 (dark green)).
          '';
        };

        helpColorBright = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Color of the bright help text used for the auto-boot countdown digit in RRGGBB format (Limine defaults to #55FF55 (bright green)).
          '';
        };

        helpHidden = lib.mkEnableOption null // {
          description = ''
            Whether or not to hide the keybinds at the top of the screen.
          '';
        };
      };
      graphicalTerminal = {
        enable = lib.mkEnableOption null // {
          default = true;
          example = false;
          description = ''
            Whether to enable the graphical terminal. Set it to false to force text mode.
          '';
        };

        font = {
          scale = lib.mkOption {
            default = null;
            example = lib.literalExpression "2x2";
            type = lib.types.nullOr lib.types.str;
            description = ''
              The scale of the font in the format <width>x<height>.
            '';
          };

          spacing = lib.mkOption {
            default = null;
            type = lib.types.nullOr lib.types.int;
            description = ''
              The horizontal spacing between characters in pixels.
            '';
          };
        };

        palette = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            A semicolon-separated array of 8 colors in the format RRGGBB:
            black, red, green, brown, blue, magenta, cyan, and gray.
          '';
        };

        brightPalette = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            A semicolon-separated array of 8 colors in the format RRGGBB:
            dark gray, bright red, bright green, yellow, bright blue, bright magenta, bright cyan, and white.
          '';
        };

        foreground = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Text foreground color (RRGGBB).
          '';
        };

        background = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Text background color (TTRRGGBB). TT is transparency.
          '';
        };

        brightForeground = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Text foreground bright color (RRGGBB).
          '';
        };

        brightBackground = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.str;
          description = ''
            Text background bright color (RRGGBB).
          '';
        };

        margin = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.int;
          description = ''
            The amount of margin around the terminal.
          '';
        };

        marginGradient = lib.mkOption {
          default = null;
          type = lib.types.nullOr lib.types.int;
          description = ''
            The thickness in pixels for the margin around the terminal.
          '';
        };
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      assertions = [
        {
          assertion =
            pkgs.stdenv.hostPlatform.isx86_64
            || pkgs.stdenv.hostPlatform.isi686
            || pkgs.stdenv.hostPlatform.isAarch64;
          message = "Limine can only be installed on aarch64 & x86 platforms";
        }
        {
          assertion = cfg.efiSupport || cfg.biosSupport;
          message = "Both UEFI support and BIOS support for Limine are disabled, this will result in an unbootable system";
        }
        {
          assertion = cfg.biosSupport -> pkgs.stdenv.hostPlatform.isx86;
          message = "Limine BIOS support is only available on x86 platforms";
        }
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        {
          assertion =
            cfg.installDeviceTree
            -> config.hardware.deviceTree.enable && config.hardware.deviceTree.name != null;
          message = "Cannot install devicetree without 'config.hardware.deviceTree.enable' enabled and 'config.hardware.deviceTree.name' set";
        }
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      ];

      boot.loader.grub.enable = lib.mkDefault false;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      boot.bootspec.extensions."org.nixos.limine" = lib.mkIf cfg.installDeviceTree {
        devicetree = "${config.hardware.deviceTree.package}/${config.hardware.deviceTree.name}";
      };

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      boot.loader.supportsInitrdSecrets = true;

      system = {
        boot.loader.id = "limine";
        build.installBootLoader =
          let
            install =
              if cfg.enableNg then
                "${lib.getExe pkgs.limine-install-ng} ${limineInstallConfig}"
              else
                pkgs.replaceVarsWith {
                  src = ./limine-install.py;
                  isExecutable = true;
                  replacements = {
                    python3 = pkgs.python3.withPackages (python-packages: [ python-packages.psutil ]);
                    configPath = limineInstallConfig;
                  };
                };

            final = pkgs.writeScript "limine-install.sh" ''
              #!${pkgs.runtimeShell}
              set -euo pipefail
              ${install} "$@"
              ${cfg.extraInstallCommands}
            '';
          in
          final;
      };
    })
    (lib.mkIf (cfg.enable && cfg.secureBoot.enable) {
      assertions = [
        {
          assertion = cfg.enrollConfig;
          message = "Disabling enrollConfig allows bypassing secure boot.";
        }
        {
          assertion = cfg.validateChecksums;
          message = "Disabling validateChecksums allows bypassing secure boot.";
        }
        {
          assertion = cfg.panicOnChecksumMismatch;
          message = "Disabling panicOnChecksumMismatch allows bypassing secure boot.";
        }
        {
          assertion = cfg.efiSupport;
          message = "Secure boot is only supported on EFI systems.";
        }
        {
          assertion = !cfg.enableEditor;
          message = "Editor is unconditionally disabled by Limine.";
        }
        {
          assertion = lib.all (
            path: builtins.hasAttr path cfg.additionalFiles
          ) cfg.secureBoot.signAdditionalFiles.skip;
          message = ''
            Every entry in boot.loader.limine.secureBoot.signAdditionalFiles.skip
            must be a key of boot.loader.limine.additionalFiles.
          '';
        }
      ];

      boot.loader.limine.enrollConfig = true;
      boot.loader.limine.validateChecksums = true;
      boot.loader.limine.panicOnChecksumMismatch = true;
    })

    # Fwupd binary needs to be signed in secure boot mode
    (lib.mkIf (cfg.enable && cfg.secureBoot.enable && config.services.fwupd.enable) {
      systemd.services.fwupd-efi = {
        description = "Sign fwupd EFI app for secure boot";
        wantedBy = [ "fwupd.service" ];
        partOf = [ "fwupd.service" ];
        before = [ "fwupd.service" ];
        # /run/fwupd-efi is populated by the fwupd module.
        after = [ "systemd-tmpfiles-setup.service" ];

        unitConfig.ConditionPathIsDirectory = "/var/lib/sbctl";
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };

        script = ''
          fwupd_efi=(${config.services.fwupd.package.fwupd-efi}/libexec/fwupd/efi/fwupd*.efi)
          for efi in "''${fwupd_efi[@]}"; do
            ${lib.getExe cfg.secureBoot.sbctl} sign -o "/run/fwupd-efi/$(basename "$efi").signed" "$efi"
          done
        '';
      };

      services.fwupd.uefiCapsuleSettings = {
        DisableShimForSecureBoot = true;
      };
    })
    (lib.mkIf (cfg.enable && cfg.secureBoot.enable && cfg.secureBoot.autoEnrollKeys.enable) {
      assertions = [
        {
          assertion = cfg.secureBoot.autoGenerateKeys;
          message = "autoEnrollKeys doesn't do anything without autoGenerateKeys.";
        }
      ];

      boot.loader.limine.secureBoot.autoGenerateKeys = true;
    })
  ];
}
