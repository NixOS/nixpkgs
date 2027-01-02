{
  stdenv,
  nixosTests,
  lib,
  edk2,
  util-linux,
  nasm,
  acpica-tools,
  llvmPackages,
  fetchFromGitLab,
  fetchpatch,
  python3,
  python3Packages,
  xorriso,
  buildPackages,
  dosfstools,
  mtools,
  fdSize2MB ? false,
  fdSize4MB ? secureBoot,
  secureBoot ? false,
  systemManagementModeRequired ? secureBoot && stdenv.hostPlatform.isx86,
  # Whether to create an nvram variables template
  # which includes the MSFT secure boot keys
  msVarsTemplate ? false,
  # When creating the nvram variables template with
  # the MSFT keys, we also must provide a certificate
  # to use as the PK and first KEK for the keystore.
  #
  # By default, we use Debian's cert. This default
  # should change to a NixOS cert once we have our
  # own secure boot signing infrastructure.
  #
  # Ignored if msVarsTemplate is false.
  vendorPkKek ? "$NIX_BUILD_TOP/debian/PkKek-1-Debian.pem",
  httpSupport ? false,
  tpmSupport ? false,
  tlsSupport ? false,
  debug ? false,
  # Usually, this option is broken, do not use it except if you know what you are
  # doing.
  sourceDebug ? false,
  projectDscPath ?
    {
      x86_64 = "OvmfPkg/OvmfPkgX64.dsc";
      aarch64 = "ArmVirtPkg/ArmVirtQemu.dsc";
      riscv64 = "OvmfPkg/RiscVVirt/RiscVVirtQemu.dsc";
      loongarch64 = "OvmfPkg/LoongArchVirt/LoongArchVirtQemu.dsc";
    }
    .${stdenv.hostPlatform.parsed.cpu.name}
      or (throw "Unsupported OVMF `projectDscPath` on ${stdenv.hostPlatform.parsed.cpu.name}"),
  fwPrefix ?
    {
      x86_64 = "OVMF";
      aarch64 = "AAVMF";
      riscv64 = "RISCV_VIRT";
      loongarch64 = "LOONGARCH_VIRT";
    }
    .${stdenv.hostPlatform.parsed.cpu.name}
      or (throw "Unsupported OVMF `fwPrefix` on ${stdenv.hostPlatform.parsed.cpu.name}"),
  metaPlatforms ? lib.subtractLists lib.platforms.i686 edk2.meta.platforms,
}:

let

  platformSpecific = {
    x86_64.msVarsArgs = {
      flavor = "OVMF_4M";
      archDir = "X64";
    };
    aarch64.msVarsArgs = {
      flavor = "AAVMF";
      archDir = "AARCH64";
    };
  };

  cpuName = stdenv.hostPlatform.parsed.cpu.name;

  inherit (platformSpecific.${cpuName}) msVarsArgs;

  # Vars generation uses a QEMU headless, so minimal should do
  varsQemu = buildPackages.qemu.override {
    minimal = true;
    hostCpuTargets = [ "${stdenv.hostPlatform.qemuArch}-softmmu" ];
  };

  version = lib.getVersion edk2;

  OvmfPkKek1AppPrefix = "4e32566d-8e9e-4f52-81d3-5bb9715f9727";

  debian-edk-src = fetchFromGitLab {
    domain = "salsa.debian.org";
    owner = "qemu-team";
    repo = "edk2";
    nonConeMode = true;
    sparseCheckout = [
      "debian/edk2-vars-generator.py"
      "debian/python"
      "debian/PkKek-1-*.pem"
      "debian/patches/OvmfPkg-X64-add-opt-org.tianocore-UninstallMemAttrPr.patch"
    ];
    tag = "debian/2025.02-8";
    hash = "sha256-n/6T5UBwW8U49mYhITRZRgy2tNdipeU4ZgGGDu9OTkg=";
  };

  buildPrefix = "Build/*/*";

  isQemuPlatform = builtins.elem projectDscPath [
    "OvmfPkg/OvmfPkgX64.dsc"
    "ArmVirtPkg/ArmVirtQemu.dsc"
    "OvmfPkg/RiscVVirt/RiscVVirtQemu.dsc"
    "OvmfPkg/LoongArchVirt/LoongArchVirtQemu.dsc"
  ];

  # QEMU firmware interop descriptors to install, keyed by file name.
  # Add an attribute to ship an additional descriptor.
  qemuDescriptors =
    let
      description = "${fwPrefix} UEFI firmware for ${cpuName}${lib.optionalString secureBoot " with Secure Boot"}";

      flashMapping = varsFile: {
        device = "flash";
        mode = "split";
        executable = {
          filename = "${placeholder "fd"}/FV/${fwPrefix}_CODE.fd";
          format = "raw";
        };
        nvram-template = {
          filename = "${placeholder "fd"}/FV/${varsFile}";
          format = "raw";
        };
      };

      common = {
        interface-types = [ "uefi" ];
        targets = [
          {
            architecture = cpuName;
            machines =
              {
                x86_64 =
                  if systemManagementModeRequired then
                    [ "pc-q35-*" ]
                  else
                    [
                      "pc-i440fx-*"
                      "pc-q35-*"
                    ];
                aarch64 = [ "virt-*" ];
                riscv64 = [ "virt*" ];
                loongarch64 = [ "virt*" ];
              }
              .${cpuName} or [ ];
          }
        ];
        features =
          lib.optionals stdenv.hostPlatform.isx86 [
            "acpi-s3"
            "amd-sev"
          ]
          ++ lib.optionals (stdenv.hostPlatform.isx86 && !systemManagementModeRequired) [ "amd-sev-es" ]
          ++ lib.optionals secureBoot [ "secure-boot" ]
          ++ lib.optionals systemManagementModeRequired [ "requires-smm" ]
          ++ lib.optionals (stdenv.hostPlatform.isx86 && !debug) [ "verbose-dynamic" ];
        tags = [ ];
      };
    in
    lib.optionalAttrs isQemuPlatform (
      {
        "50-edk2-${cpuName}${lib.optionalString secureBoot "-sb"}.json" = common // {
          inherit description;
          mapping = flashMapping "${fwPrefix}_VARS.fd";
        };
      }
      // lib.optionalAttrs msVarsTemplate {
        "40-edk2-${cpuName}${lib.optionalString secureBoot "-sb"}-enrolled.json" = common // {
          description = "${description}, Microsoft keys enrolled";
          mapping = flashMapping "${fwPrefix}_VARS.ms.fd";
          features = common.features ++ [ "enrolled-keys" ];
        };
      }
    );

in

assert msVarsTemplate -> fdSize4MB;
assert msVarsTemplate -> platformSpecific ? ${cpuName};
assert msVarsTemplate -> platformSpecific.${cpuName} ? msVarsArgs;

edk2.mkDerivation projectDscPath (finalAttrs: {
  pname = "OVMF";
  inherit version;

  outputs = [
    "out"
    "fd"
  ];

  nativeBuildInputs = [
    util-linux
    nasm
    acpica-tools
  ]
  ++ lib.optionals stdenv.cc.isClang [
    llvmPackages.bintools
    llvmPackages.llvm
  ]
  ++ lib.optionals msVarsTemplate [
    python3
    python3Packages.pexpect
    xorriso
    varsQemu
    dosfstools
    mtools
  ];

  hardeningDisable = [
    "format"
    "stackprotector"
    "pic"
    "fortify"
  ]
  ++ lib.optional stdenv.hostPlatform.isNone "relro";

  buildFlags =
    lib.concatMap
      (f: [
        "-D"
        f
      ])
      (
        # IPv6 has no reason to be disabled.
        [ "NETWORK_IP6_ENABLE=TRUE" ]
        ++ lib.optionals debug [ "DEBUG_ON_SERIAL_PORT=TRUE" ]
        ++ lib.optionals sourceDebug [ "SOURCE_DEBUG_ENABLE=TRUE" ]
        ++ lib.optionals secureBoot [ "SECURE_BOOT_ENABLE=TRUE" ]
        ++ lib.optionals systemManagementModeRequired [ "SMM_REQUIRE=TRUE" ]
        ++ lib.optionals fdSize2MB [ "FD_SIZE_2MB" ]
        ++ lib.optionals fdSize4MB [ "FD_SIZE_4MB" ]
        ++ lib.optionals httpSupport [
          "NETWORK_HTTP_ENABLE=TRUE"
          "NETWORK_HTTP_BOOT_ENABLE=TRUE"
        ]
        ++ lib.optionals tlsSupport [ "NETWORK_TLS_ENABLE=TRUE" ]
        ++ lib.optionals tpmSupport [
          "TPM_ENABLE"
          "TPM2_ENABLE"
          "TPM2_CONFIG_ENABLE"
        ]
      );

  buildConfig = if debug then "DEBUG" else "RELEASE";
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Qunused-arguments";

  env.PYTHON_COMMAND = "python3";

  postUnpack = lib.optionalDrvAttr msVarsTemplate ''
    ln -s ${debian-edk-src}/debian
  '';

  patches = [
    (debian-edk-src + "/debian/patches/OvmfPkg-X64-add-opt-org.tianocore-UninstallMemAttrPr.patch")
    (fetchpatch {
      url = "https://github.com/tianocore/edk2/commit/18200168f3a8ae07c5cbc446e2353073551698b5.patch";
      hash = "sha256-SY+0trXQPkjyzb1S8X0lEguBxzuSaLY/SGhU4bOiirg=";
    })
  ];

  postConfigure = lib.optionalDrvAttr msVarsTemplate ''
    tr -d '\n' < ${vendorPkKek} | sed \
      -e 's/.*-----BEGIN CERTIFICATE-----/${OvmfPkKek1AppPrefix}:/' \
      -e 's/-----END CERTIFICATE-----//' > vendor-cert-string
    export PYTHONPATH=$NIX_BUILD_TOP/debian/python:$PYTHONPATH
  '';

  postBuild =
    lib.optionalString (stdenv.hostPlatform.isAarch || stdenv.hostPlatform.isLoongArch64) ''
      (
      cd ${buildPrefix}/FV
      cp QEMU_EFI.fd ${fwPrefix}_CODE.fd
      cp QEMU_VARS.fd ${fwPrefix}_VARS.fd
      )
    ''
    + lib.optionalString stdenv.hostPlatform.isAarch ''
      # QEMU expects 64MiB CODE and VARS files on ARM/AARCH64 architectures
      # Truncate the firmware files to the expected size
      truncate -s 64M ${buildPrefix}/FV/${fwPrefix}_CODE.fd
      truncate -s 64M ${buildPrefix}/FV/${fwPrefix}_VARS.fd
    ''
    + lib.optionalString stdenv.hostPlatform.isRiscV ''
      truncate -s 32M ${buildPrefix}/FV/${fwPrefix}_CODE.fd
      truncate -s 32M ${buildPrefix}/FV/${fwPrefix}_VARS.fd
    ''
    + lib.optionalString msVarsTemplate ''
      (
      cd ${buildPrefix}
      # locale must be set on Darwin for invocations of mtools to work correctly
      LC_ALL=C python3 $NIX_BUILD_TOP/debian/edk2-vars-generator.py \
        --flavor ${msVarsArgs.flavor} \
        --enrolldefaultkeys ${msVarsArgs.archDir}/EnrollDefaultKeys.efi \
        --shell ${msVarsArgs.archDir}/Shell.efi \
        --code FV/${fwPrefix}_CODE.fd \
        --vars-template FV/${fwPrefix}_VARS.fd \
        --certificate `< $NIX_BUILD_TOP/$sourceRoot/vendor-cert-string` \
        --out-file FV/${fwPrefix}_VARS.ms.fd
      )
    '';

  # TODO: Usage of -bios OVMF.fd is discouraged: https://lists.katacontainers.io/pipermail/kata-dev/2021-January/001650.html
  # We should remove the isx86-specific block here once we're ready to update nixpkgs to stop using that and update the
  # release notes accordingly.
  postInstall = ''
    mkdir -vp $fd/FV
  ''
  +
    lib.optionalString
      (builtins.elem fwPrefix [
        "OVMF"
        "AAVMF"
        "RISCV_VIRT"
        "LOONGARCH_VIRT"
      ])
      ''
        mv -v $out/FV/${fwPrefix}_{CODE,VARS}.fd $fd/FV
      ''
  + lib.optionalString stdenv.hostPlatform.isx86 ''
    mv -v $out/FV/${fwPrefix}.fd $fd/FV
  ''
  + lib.optionalString msVarsTemplate ''
    mv -v $out/FV/${fwPrefix}_VARS.ms.fd $fd/FV
    ln -sv $fd/FV/${fwPrefix}_CODE{,.ms}.fd
  ''
  + lib.optionalString stdenv.hostPlatform.isAarch ''
    mv -v $out/FV/QEMU_{EFI,VARS}.fd $fd/FV
    # Add symlinks for Fedora dir layout: https://src.fedoraproject.org/rpms/edk2/blob/main/f/edk2.spec
    mkdir -vp $fd/AAVMF
    ln -s $fd/FV/AAVMF_CODE.fd $fd/AAVMF/QEMU_EFI-pflash.raw
    ln -s $fd/FV/AAVMF_VARS.fd $fd/AAVMF/vars-template-pflash.raw
  ''
  + lib.optionalString (qemuDescriptors != { }) ''
    mkdir -vp $fd/share/qemu/firmware
  ''
  + lib.concatStrings (
    lib.mapAttrsToList (name: descriptor: ''
      python3 -m json.tool > $fd/share/qemu/firmware/${name} <<'EOF'
      ${builtins.toJSON descriptor}
      EOF
    '') qemuDescriptors
  );

  dontPatchELF = true;

  passthru =
    let
      prefix = "${finalAttrs.finalPackage.fd}/FV/${fwPrefix}";
    in
    {
      mergedFirmware = "${prefix}.fd";
      firmware = "${prefix}_CODE.fd";
      variables = "${prefix}_VARS.fd";
      variablesMs =
        assert msVarsTemplate;
        "${prefix}_VARS.ms.fd";
      # This will test the EFI firmware for the host platform as part of the NixOS Tests setup.
      tests.basic-systemd-boot = nixosTests.systemd-boot.basic;
      tests.secureBoot-systemd-boot = nixosTests.systemd-boot.secureBoot;
      inherit secureBoot systemManagementModeRequired;
    };

  meta = {
    description = "Sample UEFI firmware for QEMU and KVM";
    homepage = "https://github.com/tianocore/tianocore.github.io/wiki/OVMF";
    license = lib.licenses.bsd2;
    platforms = metaPlatforms;
    maintainers = with lib.maintainers; [
      adamcstephens
      mjoerg
      sigmasquadron
    ];
  };
})
