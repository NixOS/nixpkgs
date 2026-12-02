{
  lib,
  fetchFromGitHub,
  callPackage,
  kernel,
  kernelModuleMakeFlags,
  python3,
  kmod,
  pkgsCross,
  nvidiaPackages,
}:

let
  hostStdenv = kernel.stdenv;
  referenceVersion = "580.178.04";

  rustcCross =
    (
      if hostStdenv.hostPlatform.isAarch64 then pkgsCross.aarch64-embedded else pkgsCross.x86_64-embedded
    ).buildPackages.rustc;
in
hostStdenv.mkDerivation (
  finalAttrs:
  let
    firmware = callPackage ./firmware.nix {
      inherit (finalAttrs) src version;
    };
  in
  {
    pname = "nvdriver";
    version = "0.2.0";

    src = fetchFromGitHub {
      owner = "QuixiAI";
      repo = "nvdriver";
      tag = "v${finalAttrs.version}";
      hash = "sha256-u10SPPlk+Qe8WtzVtwsh1e4eM+vq/rvOFfp0iD/Cc4o=";
    };

    nativeBuildInputs = [
      rustcCross
    ]
    ++ kernel.moduleBuildDependencies
    ++ [
      python3
      kmod
    ];

    makeFlags = kernelModuleMakeFlags ++ [
      "SYSSRC=${kernel.dev}/lib/modules/${kernel.modDirVersion}/source"
      "SYSOUT=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    ];

    buildFlags = [ "modules" ];
    installTargets = [ "modules_install" ];
    installFlags = [ "INSTALL_MOD_PATH=${placeholder "out"}" ];

    enableParallelBuilding = true;
    strictDeps = true;
    __structuredAttrs = true;

    allowedReferences = [ ];

    passthru = {
      inherit referenceVersion;

      inherit firmware;

      # The 580.178.04 userspace set the driver speaks. Its kernel modules are
      # replaced by this package, so hardware.nvidia.package can use it directly.
      driver =
        (nvidiaPackages.mkDriver {
          version = referenceVersion;
          sha256_64bit = "sha256-WXWobuRb/8tib1GuM9EWmxCBhqLqR61lHnLxP6S21vk=";
          sha256_aarch64 = "sha256-71nsXSSFDhLW91UOwffPhNtTqEzpxj6zulXvXtDE8Ek=";
          settingsSha256 = "sha256-KcrGHoR+ZMdsFyI4myU8/eVls2f8GkNSX/j2JnZndyM=";
          persistencedSha256 = "sha256-3Omj160wtWdKAZDzWt/m/cbUTQ9DMJ1rSxMrnIrKXiw=";
          openSha256 = lib.fakeHash;
        }).override
          {
            firmware = false;
          }
        // {
          mod = finalAttrs.finalPackage;
          open = finalAttrs.finalPackage;
          inherit firmware;
        };
    };

    meta = {
      description = "Clean-room Rust Linux kernel driver for NVIDIA GPUs";
      homepage = "https://github.com/QuixiAI/nvdriver";
      license = lib.licenses.mit;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      maintainers = with lib.maintainers; [ ccicnce113424 ];
    };
  }
)
