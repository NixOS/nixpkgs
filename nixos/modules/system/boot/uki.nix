{
  config,
  lib,
  pkgs,
  ...
}:

let

  cfg = config.boot.uki;

  inherit (pkgs.stdenv.hostPlatform) efiArch;

  format = pkgs.formats.ini { };

  dtAuto = config.hardware.deviceTree;
  dtAutoEnabled = dtAuto.enable && dtAuto.autoSelect.enable && dtAuto.name == null;

  ukiSettings = lib.filterAttrsRecursive (_: v: v != null) (
    lib.recursiveUpdate cfg.settings (
      lib.optionalAttrs dtAutoEnabled {
        UKI = {
          DeviceTreeAuto = "@deviceTreeAuto@";
          HWIDs = config.system.build.deviceTreeAuto.hwidDatabase;
        };
      }
    )
  );

  baseConfigFile = format.generate "ukify.conf" ukiSettings;
  autoConfigFile = pkgs.runCommand "ukify-auto.conf" { } ''
    substitute ${baseConfigFile} $out --subst-var-by deviceTreeAuto \
      "$(paste -sd ' ' ${config.system.build.deviceTreeAuto.selectedDTBPaths})"
  '';
in

{
  options = {

    boot.uki = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "Name of the UKI";
      };

      version = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = config.system.image.version;
        defaultText = lib.literalExpression "config.system.image.version";
        description = "Version of the image or generation the UKI belongs to";
      };

      tries = lib.mkOption {
        type = lib.types.nullOr lib.types.ints.unsigned;
        default = null;
        description = ''
          Number of boot attempts before this UKI is considered bad.

          If no tries are specified (the default) automatic boot assessment remains inactive.

          See documentation on [Automatic Boot Assessment](https://systemd.io/AUTOMATIC_BOOT_ASSESSMENT/) and
          [boot counting](https://uapi-group.org/specifications/specs/boot_loader_specification/#boot-counting)
          for more information.
        '';
      };

      settings = lib.mkOption {
        type = format.type;
        description = ''
          The configuration settings for ukify. These control what the UKI
          contains and how it is built.
        '';
      };

      configFile = lib.mkOption {
        type = lib.types.path;
        description = ''
          The configuration file passed to {manpage}`ukify(1)` to create the UKI.

          By default this configuration file is created from {option}`boot.uki.settings`.
        '';
      };
    };

    system.boot.loader.ukiFile = lib.mkOption {
      type = lib.types.str;
      internal = true;
      description = "Name of the UKI file";
    };

  };

  config = {

    boot.uki.name = lib.mkOptionDefault (
      if config.system.image.id != null then config.system.image.id else "nixos"
    );

    boot.uki.settings = {
      UKI = {
        Linux = lib.mkOptionDefault "${config.boot.kernelPackages.kernel}/${config.system.boot.loader.kernelFile}";
        Initrd = lib.mkOptionDefault "${config.system.build.initialRamdisk}/${config.system.boot.loader.initrdFile}";
        Cmdline = lib.mkOptionDefault "init=${config.system.build.toplevel}/init ${toString config.boot.kernelParams}";
        Stub = lib.mkOptionDefault "${config.systemd.package}/lib/systemd/boot/efi/linux${efiArch}.efi.stub";
        Uname = lib.mkOptionDefault "${config.boot.kernelPackages.kernel.modDirVersion}";
        OSRelease = lib.mkOptionDefault "@${config.system.build.etc}/etc/os-release";
        # This is needed for cross compiling.
        EFIArch = lib.mkOptionDefault efiArch;
      }
      //
        lib.optionalAttrs (config.hardware.deviceTree.enable && config.hardware.deviceTree.name != null)
          {
            DeviceTree = lib.mkOptionDefault "${config.hardware.deviceTree.package}/${config.hardware.deviceTree.name}";
          };
    };

    boot.uki.configFile = lib.mkOptionDefault (
      if dtAutoEnabled then autoConfigFile else baseConfigFile
    );

    system.boot.loader.ukiFile =
      let
        name = config.boot.uki.name;
        version = config.boot.uki.version;
        versionInfix = if version != null then "_${version}" else "";
        triesInfix = if cfg.tries != null then "+${toString cfg.tries}" else "";
      in
      name + versionInfix + triesInfix + ".efi";

    system.build = {
      uki = pkgs.runCommand config.system.boot.loader.ukiFile { } ''
        mkdir -p $out
        ${pkgs.buildPackages.systemdUkify}/lib/systemd/ukify build \
          --config=${cfg.configFile} \
          --output="$out/${config.system.boot.loader.ukiFile}"
      '';
    }
    // lib.optionalAttrs dtAutoEnabled {
      deviceTreeAutoKernel = pkgs.runCommand "device-tree-auto-kernel" { } ''
        mkdir -p $out
        args=(
          build
          --linux=${config.boot.kernelPackages.kernel}/${config.system.boot.loader.kernelFile}
          --stub=${config.systemd.package}/lib/systemd/boot/efi/linux${efiArch}.efi.stub
          --efi-arch=${efiArch}
          --os-release=
          --output=$out/${config.system.boot.loader.kernelFile}
        )
        while IFS= read -r dtb; do
          args+=(--devicetree-auto="$dtb")
        done < ${config.system.build.deviceTreeAuto.selectedDTBPaths}
        ${
          if config.system.build.deviceTreeAuto.hwidDatabase != null then
            ''
              args+=(--hwids=${config.system.build.deviceTreeAuto.hwidDatabase})
            ''
          else
            ''
              args+=(--hwids=)
            ''
        }
        ${pkgs.buildPackages.systemdUkify}/lib/systemd/ukify "''${args[@]}"
      '';
    };
  };

  meta.maintainers = with lib.maintainers; [ nikstur ];
}
