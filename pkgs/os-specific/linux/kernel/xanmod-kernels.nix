{
  lib,
  stdenv,
  fetchFromGitLab,
  buildLinux,
  variant,
  ...
}@args:

let
  # These names are how they are designated in https://xanmod.org.

  # NOTE: When updating these, please also take a look at the changes done to
  # kernel config in the xanmod version commit at
  # https://gitlab.com/xanmod/linux/-/blob/${version}/CONFIGS/x86_64/config
  # where version is majorMinor, e.g. 6.18 or 7.2
  variants = {
    # ./update-xanmod.sh lts
    lts = {
<<<<<<< HEAD
<<<<<<< HEAD
      version = "6.18.67";
      hash = "sha256-QlUEcg5gtFUfJF2C3Pd0SYq7JaE2auVBjh8C+1rL5xE=";
=======
<<<<<<< HEAD
      version = "6.18.67";
      hash = "sha256-QlUEcg5gtFUfJF2C3Pd0SYq7JaE2auVBjh8C+1rL5xE=";
=======
      version = "6.18.68";
      hash = "sha256-yxuYgdOHVpZXDKVHWHMSzXB3nvp8dnGC3oDyx6yUOLY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      version = "6.18.68";
      hash = "sha256-yxuYgdOHVpZXDKVHWHMSzXB3nvp8dnGC3oDyx6yUOLY=";
=======
      version = "6.18.67";
      hash = "sha256-QlUEcg5gtFUfJF2C3Pd0SYq7JaE2auVBjh8C+1rL5xE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      isLTS = true;
    };
    # ./update-xanmod.sh main
    main = {
<<<<<<< HEAD
<<<<<<< HEAD
      version = "7.3.8";
      hash = "sha256-P9s2pL9sacjqmqm/tBePthjvDK6NWXWQH1yaVit5FrM=";
=======
<<<<<<< HEAD
      version = "7.3.8";
      hash = "sha256-P9s2pL9sacjqmqm/tBePthjvDK6NWXWQH1yaVit5FrM=";
=======
      version = "7.3.9";
      hash = "sha256-/Y0F4h3p886O5SXZWBtpUC8euTAVqtNOXVyer3F8i9c=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      version = "7.3.9";
      hash = "sha256-/Y0F4h3p886O5SXZWBtpUC8euTAVqtNOXVyer3F8i9c=";
=======
      version = "7.3.8";
      hash = "sha256-P9s2pL9sacjqmqm/tBePthjvDK6NWXWQH1yaVit5FrM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };

  # nixpkgs-update: no auto update

  xanmodKernelFor =
    {
      version,
      suffix ? "xanmod1",
      hash,
      isLTS ? false,
    }:
    buildLinux (
      args
      // rec {
        inherit version;
        pname = "linux-xanmod";
        modDirVersion = lib.versions.pad 3 "${version}-${suffix}";

        src = fetchFromGitLab {
          owner = "xanmod";
          repo = "linux";
          rev = modDirVersion;
          inherit hash;
        };

        structuredExtraConfig =
          with lib.kernel;
          {
            # CPUFreq governor Performance
            CPU_FREQ_DEFAULT_GOV_PERFORMANCE = lib.mkOverride 60 yes;
            CPU_FREQ_DEFAULT_GOV_SCHEDUTIL = lib.mkOverride 60 no;

            # Preemption
            PREEMPT = lib.mkOverride 60 yes;

            # Google's BBRv3 TCP congestion Control
            TCP_CONG_BBR = yes;
            DEFAULT_BBR = yes;

            # Preemptive tickless idle kernel
            HZ = freeform "250";
            HZ_250 = yes;
            NO_HZ = no;
            NO_HZ_FULL = lib.mkOverride 60 no;
            NO_HZ_IDLE = yes;

            # CPU idle governors favored
            CPU_IDLE_GOV_HALTPOLL = yes; # Already enabled
            CPU_IDLE_GOV_LADDER = yes;
            CPU_IDLE_GOV_TEO = yes;

            # RCU_BOOST and RCU_EXP_KTHREAD
            RCU_EXPERT = yes;
            RCU_FANOUT = freeform "64";
            RCU_FANOUT_LEAF = freeform "16";
            RCU_BOOST = yes;
            RCU_BOOST_DELAY = freeform "0";
            RCU_EXP_KTHREAD = yes;
            RCU_NOCB_CPU = yes;
            RCU_DOUBLE_CHECK_CB_TIME = yes;

            # x86 features
            X86_FRED = yes;
            X86_POSTED_MSI = yes;

            # Canonical's Android Binder IPC driver, built as module
            ANDROID_BINDER_IPC = lib.mkOverride 60 module;
            ANDROID_BINDERFS = lib.mkOverride 60 module;
          }
          // lib.optionalAttrs (lib.versionOlder (lib.versions.majorMinor version) "7.0") {
            PREEMPT_VOLUNTARY = lib.mkOverride 60 no;
          }
          // lib.optionalAttrs (lib.versionAtLeast (lib.versions.majorMinor version) "6.13") {
            # Lazy preemption
            PREEMPT = lib.mkOverride 70 no;
            PREEMPT_LAZY = yes;
          };

        extraPassthru.updateScript = {
          command = [
            ./update-xanmod.sh
            variant
          ];
          supportedFeatures = [
            "commit"
          ];
        };

        inherit isLTS;

        extraMeta = {
          branch = lib.versions.majorMinor version;
          maintainers = with lib.maintainers; [
            moni
            lovesegfault
            atemu
            zzzsy
            eljamm
          ];
          teams = [ ];
          description = "Built with custom settings and new features built to provide a stable, responsive and smooth desktop experience";
          broken = stdenv.hostPlatform.isAarch64;
        };
      }
      // (args.argsOverride or { })
    );
in
xanmodKernelFor variants.${variant}
