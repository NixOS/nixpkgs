{
  dtc,
  fetchFromGitHub,
  lib,
  nix-update-script,
  nukeReferences,
  pkgsBuildBuild,
  stdenv,
}:

let
  defaultVersion = "4.11.0";

  defaultSrc = fetchFromGitHub {
    owner = "OP-TEE";
    repo = "optee_os";
    tag = defaultVersion;
    hash = "sha256-d/E1FaP7NmSRQyWx9Gly3QjCW31H+xkiB5Ih8u5n00o=";
  };

  buildOptee = lib.makeOverridable (
    {
      version ? null,
      src ? null,
      platform,
      extraMakeFlags ? [ ],
      extraMeta ? { },
      filesToInstall ? null,
      ...
    }@args:

    let
      inherit (stdenv.hostPlatform)
        is64bit
        isAarch32
        isAarch64
        isRiscV
        ;

      taTarget =
        {
          "arm" = "ta_arm32";
          "aarch64" = "ta_arm64";
          "riscv32" = "ta_rv32";
          "riscv64" = "ta_rv64";
        }
        .${stdenv.hostPlatform.qemuArch};

      coreFiles =
        if filesToInstall != null then
          filesToInstall
        else if isRiscV then
          [
            "tee.elf"
            "tee.bin"
          ]
        else
          [
            "tee.elf"
            "tee-pageable_v2.bin"
            "tee.bin"
            "tee-header_v2.bin"
            "tee-pager_v2.bin"
            "tee-raw.bin"
          ];
    in
    stdenv.mkDerivation (
      {
        pname = "optee-os-${platform}";

        version = if src == null then defaultVersion else version;

        src = if src == null then defaultSrc else src;

        postPatch = ''
          patchShebangs $(find -type d -name scripts -printf '%p ')
        '';

        outputs = [
          "out"
          "devkit"
        ];

        strictDeps = true;
        __structuredAttrs = true;

        enableParallelBuilding = true;

        depsBuildBuild = [ pkgsBuildBuild.stdenv.cc ];

        nativeBuildInputs = [
          dtc
          nukeReferences
          (pkgsBuildBuild.python3.withPackages (
            p: with p; [
              pyelftools
              cryptography
            ]
          ))
        ];

        makeFlags = [
          "O=out"
          "PLATFORM=${platform}"
          "CFG_USER_TA_TARGETS=${taTarget}"
        ]
        ++ (lib.optionals isRiscV [
          "ARCH=riscv"
          "CROSS_COMPILE${if is64bit then "64" else "32"}=${stdenv.cc.targetPrefix}"
        ])
        ++ (lib.optionals isAarch32 [
          "CFG_ARM32_core=y"
          "CROSS_COMPILE32=${stdenv.cc.targetPrefix}"
        ])
        ++ (lib.optionals isAarch64 [
          "CFG_ARM64_core=y"
          "CROSS_COMPILE64=${stdenv.cc.targetPrefix}"
        ])
        ++ extraMakeFlags;

        installPhase = ''
          runHook preInstall

          mkdir -p $out
          cp ${lib.concatMapStringsSep " " (file: "out/core/${file}") coreFiles} $out
          nuke-refs $out/*

          cp -r out/export-${taTarget} $devkit

          runHook postInstall
        '';

        # The conventional build system for OPTEE trusted applications accepts
        # a TA_DEV_KIT_DIR parameter, which expects all artifacts (headers and
        # libraries) to exist in that directory. We populate a "devkit" Nix
        # output for this purpose, but we must also tell the multiple-output
        # setup hook to not move our artifacts after we populate this
        # directory.
        outputDev = "devkit";
        outputLib = "devkit";

        passthru.updateScript = nix-update-script { };

        meta = {
          description = "Trusted Execution Environment";
          homepage = "https://github.com/OP-TEE/optee_os";
          changelog = "https://github.com/OP-TEE/optee_os/blob/${defaultVersion}/CHANGELOG.md";
          license = lib.licenses.bsd2;
          maintainers = [
            lib.maintainers.jmbaur
            lib.maintainers.tomfitzhenry
            lib.maintainers.dmfrpro
          ];
        }
        // extraMeta;
      }
      // removeAttrs args [
        "extraMeta"
        "filesToInstall"
      ]
    )
  );
in
{
  inherit buildOptee;

  opteeQemuArm = buildOptee {
    platform = "vexpress";
    extraMakeFlags = [ "PLATFORM_FLAVOR=qemu_virt" ];
    extraMeta.platforms = [ "armv7l-linux" ];
  };

  opteeQemuAarch64 = buildOptee {
    platform = "vexpress";
    extraMakeFlags = [ "PLATFORM_FLAVOR=qemu_armv8a" ];
    extraMeta.platforms = [ "aarch64-linux" ];
  };

  opteeQemuRiscv64 = buildOptee {
    platform = "virt";
    extraMeta.platforms = [ "riscv64-linux" ];
  };

  opteeAllwinnerA64 = buildOptee {
    platform = "sunxi";
    extraMakeFlags = [ "PLATFORM_FLAVOR=sun50i_a64" ];
    extraMeta.platforms = [ "aarch64-linux" ];
  };

  opteeRockchipRK3399 = buildOptee {
    platform = "rockchip";
    extraMakeFlags = [ "PLATFORM_FLAVOR=rk3399" ];
    extraMeta.platforms = [ "aarch64-linux" ];
  };

  opteeRockchipRK3588 = buildOptee {
    platform = "rockchip";
    extraMakeFlags = [ "PLATFORM_FLAVOR=rk3588" ];
    extraMeta.platforms = [ "aarch64-linux" ];
  };
}
