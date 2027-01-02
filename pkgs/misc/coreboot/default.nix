# Generic coreboot.rom builder
#
# The `custom` builder accepts either a miniconfig as `config` argument,
# full config as `fullConfig` argument or `structuredConfig`
# argument, which is a set, similar to kernel kconfig.
# These are mutually exclusive.
# For more details, see
# https://doc.coreboot.org/getting_started/kconfig.html

{
  stdenv,
  lib,
  coreboot-toolchain,
  coreboot-utils,
  nvramtool,
  writeText,
  callPackage,
  runCommand,
  nixosTests,
}:
let
  buildCoreboot = lib.makeOverridable (
    {
      config ? null, # use miniconfig (savedefconfig output)
      fullConfig ? null, # use full config verbatim
      structuredConfig ? {
        # use structuredConfig (default)
        CONFIG_PAYLOAD_ELF = lib.kernel.yes;
        CONFIG_PAYLOAD_FILE = lib.kernel.freeform "payloads/coreinfo/build/coreinfo.elf";
      },
    }:
    let
      # coerce x86_64 to i386
      platform =
        if stdenv.hostPlatform.linuxArch == "x86_64" then "i386" else stdenv.hostPlatform.linuxArch;

      toolchain =
        if lib.hasAttr platform coreboot-toolchain then
          coreboot-toolchain.${platform}
        else
          throw "Missing coreboot-toolchain.${platform} matching host architecture";

      evaluatedStructuredConfig =
        let
          module = import ../../../nixos/modules/system/boot/kernel_config.nix;
          moduleStructuredConfig = (
            lib.evalModules {
              modules = [
                module
                {
                  settings = structuredConfig;
                  _file = "structuredConfig";
                }
              ];
            }
          );
        in
        moduleStructuredConfig.config;

      generateCorebootKConf =
        exprs:
        let
          isNumber =
            c:
            builtins.elem c [
              "0"
              "1"
              "2"
              "3"
              "4"
              "5"
              "6"
              "7"
              "8"
              "9"
            ];
          mkConfigLine =
            key: item:
            let
              val =
                if item.freeform != null then
                  # do not quote numbers or hex integers
                  if
                    builtins.all isNumber (lib.stringToCharacters item.freeform)
                    || lib.strings.hasPrefix "0x" item.freeform
                  then
                    "${item.freeform}"
                  else
                    "\"${item.freeform}\""
                else
                  item.tristate;
            in
            if val == null then "# ${key} is not set" else "${key}=${val}";
          mkConf = cfg: lib.concatStringsSep "\n" (lib.mapAttrsToList mkConfigLine cfg);
        in
        mkConf exprs;

      useMiniConfig = lib.isPath config;
      useFullConfig = lib.isPath fullConfig;

      configFile =
        let
          xor = a: b: (a || b) && (!(a && b));
        in
        if xor (xor useMiniConfig useFullConfig) (structuredConfig != { }) then
          if useFullConfig then
            fullConfig
          else if useMiniConfig then
            config
          else
            writeText "coreboot-config" (generateCorebootKConf evaluatedStructuredConfig.settings)
        else
          throw ''
            Supply one of `config`, `fullConfig` or `structuredConfig`.
            The variables are mutually exclusive.
          '';

    in
    stdenv.mkDerivation (finalAttrs: {
      name = "coreboot.rom";

      inherit (toolchain) src version;

      # STRIP used as variable in payloads/libpayload/Makefile.payload
      # set it to debug like the Makefile.payload does,
      # fixes (when building i.e. coreinfo.elf payload)
      # i386-elf-objcopy: unrecognized option '--strip-strip'
      makeFlags = [ "STRIP=debug" ];

      strictDeps = true;
      __structuredAttrs = true;

      nativeBuildInputs = [
        toolchain
      ];

      postPatch = ''
        patchShebangs .
      '';

      configurePhase = ''
        cp ${configFile} .config

        ${lib.optionalString (!useFullConfig) ''
          make olddefconfig
        ''}
      '';

      enableParallelBuilding = true;

      installPhase = ''
        mkdir $out
        ls -l .config
        ls -l build
        mv .config $out/
        mv build/coreboot.rom $out/
      '';

      meta = {
        inherit (toolchain.meta) homepage license maintainers;
        description = "Coreboot rom";
        platforms = [
          "x86_64-linux"
          "i686-linux"
        ];
      };

      passthru = {
        cbfsAdd = lib.flip corebootCbfsAdd finalAttrs.finalPackage;
        configFile = configFile;
        settings = evaluatedStructuredConfig.settings;
        tests = { inherit (nixosTests) coreboot; };
      };
    })
  );

  # Add files to CBFS ROM using cbfstool
  corebootCbfsAdd =
    files: rom:
    let
      mkCommand = key: path: ''
        cbfstool \
          "$out/coreboot.rom" \
          add \
          -f ${path} \
          -n ${key} \
          -t raw
      '';
    in
    runCommand "cbfs-add-coreboot.rom"
      {
        nativeBuildInputs = [
          coreboot-utils
        ];
        strictDeps = true;
        __structuredAttrs = true;
      }
      ''
        mkdir $out
        cp -a ${rom}/. $out/
        chmod +w "$out/coreboot.rom"
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList mkCommand files)}
        cbfstool "$out/coreboot.rom" print
      '';

  corebootGrub2Elf = callPackage ./grub2-elf.nix { };
in
{
  inherit buildCoreboot corebootCbfsAdd corebootGrub2Elf;

  corebootNixosTestROM =
    let
      grubCfg = writeText "grubCfg" ''
        serial
        terminal_input --append serial
        terminal_output --append serial

        set default="0"
        set timeout=1
        menuentry 'load os' --class os {
          search --set=drive1 --label BOOT
          configfile ($drive1)/grub/grub.cfg
        }
      '';
    in
    (buildCoreboot {
      structuredConfig = {
        # NixOS tests default to q35 qemu machine
        CONFIG_BOARD_EMULATION_QEMU_X86_Q35 = lib.kernel.yes;
        # include grub2 and coreinfo
        CONFIG_PAYLOAD_ELF = lib.kernel.yes;
        CONFIG_PAYLOAD_FILE = lib.kernel.freeform "${corebootGrub2Elf}";
        CONFIG_COREINFO_SECONDARY_PAYLOAD = lib.kernel.yes;
        # framebuffer support
        CONFIG_LINEAR_FRAMEBUFFER = lib.kernel.yes;
        CONFIG_GENERIC_LINEAR_FRAMEBUFFER = lib.kernel.yes;
      };
    }).cbfsAdd
      { "etc/grub.cfg" = grubCfg; };
}
