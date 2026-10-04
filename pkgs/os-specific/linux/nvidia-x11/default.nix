{
  lib,
  newScope,
  stdenv,
  fetchFromGitHub,
  fetchgit,
  fetchpatch,
  replaceVars,
  # Set when `linuxPackages` instantiates this, the only place the kernel modules are built.
  kernel ? null,
  # The kernel's common make flags, needed by the module build and passed only with `kernel`.
  kernelModuleMakeFlags ? [ ],
}:

lib.makeScope newScope (
  self:
  let
    generic = self.callPackage ./generic.nix;

    mkBranch = args: lib.recurseIntoAttrs (generic (args // { inherit kernel kernelModuleMakeFlags; }));

    selectHighestVersion = a: b: if lib.versionOlder a.version b.version then b else a;
  in
  {
    mkDriver = mkBranch;

    # Derived from `self`, so adding a branch above is enough. Skipped while
    # filtering, since reading it would recurse.
    branches = builtins.filter (name: name != "branches" && self.${name} ? branch) (
      builtins.attrNames self
    );

    # Official Unix Drivers - https://www.nvidia.com/en-us/drivers/unix/
    # Branch/Maturity data - http://people.freedesktop.org/~aplattner/nvidia-versions.txt

    # Policy: use the highest stable version as the default (on our master).
    stable = if stdenv.hostPlatform.system == "i686-linux" then self.legacy_390 else self.production;

    latest = selectHighestVersion self.production self.new_feature;

    bleeding_edge = selectHighestVersion self.latest self.beta;

    production = mkBranch {
      branch = "production";
      version = "620.85.02";
      sha256_64bit = "sha256-fk2KHmkMo9S5vVZQ0ZRQuGTvlw600Kizp038uEOV5TQ=";
      sha256_aarch64 = "sha256-h30YwEDEoCJG7wpY3zQ9xgajWTrbn8NCvEnm/Tb4vfI=";
      openSha256 = "sha256-zSUiGs3gZfi86agNlIcOMeLKa3xCzpwfVaIunoqRIAw=";
      settingsSha256 = "sha256-FNI2CPrH4Bwde4lHH4jiR8veuZLkz9mzJqnYfRRkMws=";
      persistencedSha256 = "sha256-VpnStvOPKS7teaUY3enObBuDSaS4F1p71ZyXBV8T8as=";
      modprobeSha256 = "sha256-RgiTZbB9YJDztAMEOS7EDLg6uoEZPHWgaC2Q2txuTkA=";
    };

    new_feature = mkBranch {
      branch = "new_feature";
      version = "615.78.08";
      sha256_64bit = "sha256-Pj9t3cLudnoIGFMAr3vjyyhuznZpjS3eNSRZl4LQf/4=";
      sha256_aarch64 = "sha256-UHYBE1AYHoGgMfD9AS/jX+S+N8eCDWUft6qolK9Eejc=";
      openSha256 = "sha256-4HMf9lyCUU4FkpHyiUkk4cmiCSm/pu5eAccTSRz3AjY=";
      settingsSha256 = "sha256-inDRpG02sdDgHmlqgu/DsgK8OFdOt1fZIYyXdhlGC/c=";
      persistencedSha256 = "sha256-RzeR6Ldct6MUxjnXRyThdh5Y3jjMehTVg85MtwuWNX4=";
      modprobeSha256 = "sha256-ZAcooGeOaF3JQ4fzVG3SH7UE5skd/xzt/dGWEPuR4K4=";
    };

    beta = mkBranch {
      branch = "beta";
      version = "595.45.04";
      sha256_64bit = "sha256-zUllSSRsuio7dSkcbBTuxF+dN12d6jEPE0WgGvVOj14=";
      sha256_aarch64 = "sha256-jl6lQWsgF6ya22sAhYPpERJ9r+wjnWzbGnINDpUMzsk=";
      openSha256 = "sha256-zkNIsepBEgDwlw0GvSB0CoZk3Zozsv6peqprs62U3rU=";
      settingsSha256 = "sha256-Y45pryyM+6ZTJyRaRF3LMKaiIWxB5gF5gGEEcQVr9nA=";
      persistencedSha256 = "sha256-5FoeUaRRMBIPEWGy4Uo0Aho39KXmjzQsuAD9m/XkNpA=";
      modprobeSha256 = "sha256-DDeSu6R1JsUux77LfsrAVBTwW6MPu6P1v8W4o2VCN2g=";
    };

    # Vulkan developer beta driver
    # See here for more information: https://developer.nvidia.com/vulkan-driver
    vulkan_beta = mkBranch rec {
      branch = "vulkan_beta";
      version = "621.73.07";
      persistencedVersion = "620.85.02";
      settingsVersion = "620.85.02";
      modprobeVersion = "620.85.02";
      sha256_64bit = "sha256-1RiQRR6VT0p86YdRQ1eIPeMWhPd/2TYB+z+0NhcRIbA=";
      sha256_aarch64 = "sha256-rV0t6AfxTx2ABZAPHT72NFM1QctmQqSfl8iiVOeSBh8=";
      openSha256 = "sha256-r1/CXnBikyvi1Jw/9ixTL+XMygnxI4401cg6l/6PNMI=";
      settingsSha256 = "sha256-FNI2CPrH4Bwde4lHH4jiR8veuZLkz9mzJqnYfRRkMws=";
      persistencedSha256 = "sha256-VpnStvOPKS7teaUY3enObBuDSaS4F1p71ZyXBV8T8as=";
      modprobeSha256 = "sha256-RgiTZbB9YJDztAMEOS7EDLg6uoEZPHWgaC2Q2txuTkA=";
      url = "https://developer.nvidia.com/downloads/assets/gameworks/downloads/secure/Vulkan_Beta_Drivers/NVIDIA-Linux-${stdenv.hostPlatform.parsed.cpu.name}-${version}.run";
    };

    # data center driver compatible with current default cudaPackages
    dc = self.dc_580;

    dc_590 = mkBranch rec {
      branch = "dc_590";
      version = "590.48.01";
      url = "https://us.download.nvidia.com/tesla/${version}/NVIDIA-Linux-x86_64-${version}.run";
      sha256_64bit = "sha256-ueL4BpN4FDHMh/TNKRCeEz3Oy1ClDWto1LO/LWlr1ok=";
      persistencedSha256 = "sha256-wsNeuw7IaY6Qc/i/AzT/4N82lPjkwfrhxidKWUtcwW8=";
      modprobeSha256 = "sha256-Vtp5FDDmzbwtDe11O0w/S8Mptpp8Li21/gBfJzfE0/g=";
      fabricmanagerSha256 = "sha256-f/AQ8HrgoqBQyXNrXA/UaI4OMQ9QcjjYWIhr1/5uM74=";
      openSha256 = "sha256-uGQQkQf1oKkGhOXgJ3IzQX1NkB7cGFcnl0HWuqeN8d4=";
      useSettings = false;
      usePersistenced = true;
      useFabricmanager = true;
    };

    dc_580 = mkBranch rec {
      branch = "dc_580";
      version = "580.196.07";
      url = "https://us.download.nvidia.com/tesla/${version}/NVIDIA-Linux-x86_64-${version}.run";
      sha256_64bit = "sha256-CqsFGNtTz3PEEtx/MrvIUMqV6DnYkj0N5L/0LByRac4=";
      persistencedSha256 = "sha256-s7nI5BlnUwwPVoDjdete6B2wjDcoVgDd0UK9aZBrk00=";
      modprobeSha256 = "sha256-75K0+mHQyc+ScZSoBjeK76IcvJUS8sPJ/M7OoUoZfxY=";
      fabricmanagerSha256 = "sha256-vPpghqaneD4EpmU5MYVVgyVyXLmRfS/scHwuLvr1rQQ=";
      openSha256 = "sha256-wzv2hJKTHHzJgHVal3qnQeJChpcwgPb07+cMqX4rxi4=";
      useSettings = false;
      usePersistenced = true;
      useFabricmanager = true;
    };

    dc_570 = mkBranch rec {
      branch = "dc_570";
      version = "570.172.08";
      url = "https://us.download.nvidia.com/tesla/${version}/NVIDIA-Linux-x86_64-${version}.run";
      sha256_64bit = "sha256-AlaGfggsr5PXsl+nyOabMWBiqcbHLG4ij617I4xvoX0=";
      persistencedSha256 = "sha256-x4K0Gp89LdL5YJhAI0AydMRxl6fyBylEnj+nokoBrK8=";
      modprobeSha256 = "sha256-Sk5ogsasf6DBz0j54dhlqZp7p8swnNnvITkdIudc69k=";
      fabricmanagerSha256 = "sha256-jSTKzeRVTUcYma1Cb0ajSdXKCi6KzUXCp2OByPSWSR4=";
      openSha256 = "sha256-bwJQUj7eEM7XMji1bjS8T1Uw3qJtSE+fzZCtBKyHPH0=";
      useSettings = false;
      usePersistenced = true;
      useFabricmanager = true;
    };

    # Update note:
    # If you add a legacy driver here, also update `top-level/linux-kernels.nix`,
    # adding to the `nvidia_x11_legacy*` entries.

    # LTSB supported until Aug 2028
    legacy_580 = mkBranch {
      branch = "legacy_580";
      version = "580.196.11";
      sha256_64bit = "sha256-/8mehS0xzA0B0kajU3TI/xgDW0rbMo6tTNBu+HjaxX4=";
      sha256_aarch64 = "sha256-OEmotMtzovJ/jjGL6z+Dm9ClpbVqyS89yykymgvGzAQ=";
      # https://github.com/NVIDIA/open-gpu-kernel-modules/commits/580-linux-compat/
      openSrc = fetchFromGitHub {
        owner = "NVIDIA";
        repo = "open-gpu-kernel-modules";
        rev = "f35bc0d0db2bcde87116902f0fe136a095c4df46";
        hash = "sha256-HpGabVJbFQ/HQbjfKJSlHn2ClV7YeX68u6H+SbJB0T4=";
      };
      settingsSha256 = "sha256-ofNYUxXGOtC5F1X1C04pd/3JFV931ovWDatkiId9nzA=";
      persistencedSha256 = "sha256-cb0YHUtOg7LCXVzfak6j567DW2SN3tTReFMOL/QT7Zc=";
      modprobeSha256 = "sha256-jGjaZ3Tf9+KBZmNnh1zt2nA1Yr2iih/flc5gaiSqlKU=";

      # Only fixes for proprietary kernel module
      patches = [
        # cherry-pick eeb7ac9945eecec32e048773bdad4763c22b71ad and f2803fc148fc217cd0050cf3c95db48ccbdb4b6d from
        # https://github.com/NVIDIA/open-gpu-kernel-modules/commits/580-linux-compat/
        ./legacy580-compat.patch
      ];
    };

    # Last one without the bug reported here:
    # https://bbs.archlinux.org/viewtopic.php?pid=2155426#p2155426
    legacy_535 = mkBranch {
      branch = "legacy_535";
      version = "535.288.01";
      sha256_64bit = "sha256-8gwy/W7NH3BcbfJ5fAwIQlPs9/9I8sNH+Co5YZiC7OE=";
      sha256_aarch64 = "sha256-2d3RYzU+W4uS6mUvpCNCfoVcAJA/aerNwm7Xbg0YJBo=";
      openSha256 = "sha256-cepwckGQ7L+HV5B+1vROQfGQKzVeGM0/i6exSnuy2do=";
      settingsSha256 = "sha256-hN4IWAD/M+th7brbzdBtgOQ2P1QUVrrWITgVGiuCxWw=";
      persistencedSha256 = "sha256-q061VN6om3UzbpWD7+tJJVgU/e2YCJF4IgEv53qx9ZA=";
      modprobeSha256 = "sha256-4GYNBKQthFpV3BnFQkUTkElcemssyV0oKGzDzHbSWW0=";
    };

    # Last one supporting Kepler architecture
    legacy_470 =
      let
        # Updated variant of AUR nvidia-470xx-dkms patches
        aurPatches = fetchFromGitHub {
          owner = "joanbm";
          repo = "nvidia-470xx-linux-mainline";
          rev = "b68e153b018bb0b5cd4cbd72cb66c84e3b7d18e9";
          hash = "sha256-iXq5+UO1+Kk2C6wzodXqVeSjKKYV0c4AGtc00UYfeik=";
        };
      in
      mkBranch {
        branch = "legacy_470";
        version = "470.256.02";
        sha256_64bit = "sha256-1kUYYt62lbsER/O3zWJo9z6BFowQ4sEFl/8/oBNJsd4=";
        sha256_aarch64 = "sha256-e+QvE+S3Fv3JRqC9ZyxTSiCu8gJdZXSz10gF/EN6DY0=";
        settingsSha256 = "sha256-kftQ4JB0iSlE8r/Ze/+UMnwLzn0nfQtqYXBj+t6Aguk=";
        persistencedSha256 = "sha256-iYoSib9VEdwjOPBP1+Hx5wCIMhW8q8cCHu9PULWfnyQ=";
        modprobeSha256 = "sha256-x2bMn0Hjb8axAdqhjODFvKR875DhP7R3OiwxI3FVy1M=";

        patches = map (patch: "${aurPatches}/patches/${patch}") [
          "0001-Fix-conftest-to-ignore-implicit-function-declaration.patch"
          "0002-Fix-conftest-to-use-a-short-wchar_t.patch"
          "0003-Fix-conftest-to-use-nv_drm_gem_vmap-which-has-the-se.patch"
          "kernel-6.10.patch"
          "kernel-6.12.patch"
          "nvidia-470xx-fix-gcc-15.patch"
          "nvidia-470xx-fix-linux-6.13.patch"
          "nvidia-470xx-fix-linux-6.14.patch"
          "nvidia-470xx-fix-linux-6.15.patch"
          "nvidia-470xx-fix-linux-6.17.patch"
          "nvidia-470xx-fix-linux-6.19-part1.patch"
          "nvidia-470xx-fix-linux-6.19-part2.patch"
          "nvidia-470xx-fix-linux-7.0.patch"
          "nvidia-470xx-fix-linux-7.2-part1.patch"
          "nvidia-470xx-fix-linux-7.2-part2.patch"
          "nvidia-470xx-fix-linux-7.2-part3.patch"
          "nvidia-470xx-fix-linux-7.3.patch"
        ];
        patchFlags = [
          "-p1"
          "--directory=kernel"
        ];
      };

    # Last one supporting x86
    legacy_390 =
      let
        # Source corresponding to https://aur.archlinux.org/packages/nvidia-390xx-dkms
        aurPatches = fetchgit {
          url = "https://aur.archlinux.org/nvidia-390xx-utils.git";
          rev = "2df85fee07fffc9a889c3dde21899ef209ac2d55";
          hash = "sha256-pWEH0GFuSD8rUafcg2weDFeOMqGrS437hUijOUMFz4k=";
        };
      in
      mkBranch {
        branch = "legacy_390";
        version = "390.157";
        sha256_32bit = "sha256-VdZeCkU5qct5YgDF8Qgv4mP7CVHeqvlqnP/rioD3B5k=";
        sha256_64bit = "sha256-W+u8puj+1da52BBw+541HxjtxTSVJVPL3HHo/QubMoo=";
        settingsSha256 = "sha256-uJZO4ak/w/yeTQ9QdXJSiaURDLkevlI81de0q4PpFpw=";
        persistencedSha256 = "sha256-NuqUQbVt80gYTXgIcu0crAORfsj9BCRooyH3Gp1y1ns=";
        modprobeSha256 = "sha256-RxFTC1Nc8f6Gzlvllsa4QGwNurfOocvC4QC4gPYO3lY=";

        patches = map (patch: "${aurPatches}/${patch}") [
          "kernel-4.16+-memory-encryption.patch"
          "kernel-6.2.patch"
          "kernel-6.3.patch"
          "kernel-6.4.patch"
          "kernel-6.5.patch"
          "kernel-6.6.patch"
          "kernel-6.8.patch"
          "gcc-14.patch"
          "kernel-6.10.patch"
          "kernel-6.12.patch"
          "kernel-6.13.patch"
          "kernel-6.14.patch"
          "gcc-15.patch"
          "kernel-6.15.patch"
          "kernel-6.17.patch"
          "kernel-6.19.patch"
          "kernel-6.18-nv_workqueue_flush.patch"
          "kernel-7.0.patch"
        ];
        brokenFrom = "7.2";

        # fixes the bug described in https://bbs.archlinux.org/viewtopic.php?pid=2083439#p2083439
        # see https://bbs.archlinux.org/viewtopic.php?pid=2083651#p2083651
        # and https://bbs.archlinux.org/viewtopic.php?pid=2083699#p2083699
        postInstall = ''
          mv $out/lib/tls/* $out/lib
          rmdir $out/lib/tls
        '';
      };

    legacy_340 =
      let
        # Source corresponding to https://aur.archlinux.org/packages/nvidia-340xx-dkms
        aurPatches = fetchFromGitHub {
          owner = "archlinux-jerry";
          repo = "nvidia-340xx";
          rev = "09154c494dbaa6368bf85c24d1d07956a4bf789a";
          hash = "sha256-O6UaPV03c0XcN5F5yIGXDb0fBfhtAIzuj/PbKeSMjmg=";
        };
        patchset = [
          "0001-kernel-5.7.patch"
          "0002-kernel-5.8.patch"
          "0003-kernel-5.9.patch"
          "0004-kernel-5.10.patch"
          "0005-kernel-5.11.patch"
          "0006-kernel-5.14.patch"
          "0007-kernel-5.15.patch"
          "0008-kernel-5.16.patch"
          "0009-kernel-5.17.patch"
          "0010-kernel-5.18.patch"
          "0011-kernel-6.0.patch"
          "0012-kernel-6.2.patch"
          "0013-kernel-6.3.patch"
          "0014-kernel-6.5.patch"
          "0015-kernel-6.6.patch"
          "0016-kernel-6.8.patch"
          "0017-gcc-14.patch"
          "0018-gcc-15.patch"
          "0019-kernel-6.15.patch"
        ];
      in
      mkBranch {
        branch = "legacy_340";
        version = "340.108";
        sha256_32bit = "sha256-IDKq1hLZ868a7Pl5z9/kI9eap2kp74v406QDB29QfMo=";
        sha256_64bit = "sha256-xnHU8bfAm8GvB5uYtEetsG1wSwT4AvcEWmEfpQEztxs=";
        settingsSha256 = "sha256-ZPgdw7Rn3dj51veJVxFF9Xody/p2q8ymt+FW4JhMon4=";
        persistencedSha256 = "sha256-dtq9L9hUTsCaVlHpkToBkhn+MRsj4Vqj8eH1aoftpKs=";
        modprobeSha256 = "sha256-aEVCKYliPCk8SJybZ/wcgU8bppmx7tlAUuOaAQqJgeQ=";
        useGLVND = false;

        brokenFrom = "6.19";
        patches = map (patch: "${aurPatches}/${patch}") patchset ++ [
          (replaceVars ./legacy340-for-nix-kernel-modules.patch {
            inherit (builtins) storeDir;
          })
        ];

        # fixes the bug described in https://bbs.archlinux.org/viewtopic.php?pid=2083439#p2083439
        # see https://bbs.archlinux.org/viewtopic.php?pid=2083651#p2083651
        # and https://bbs.archlinux.org/viewtopic.php?pid=2083699#p2083699
        postInstall = ''
          mv $out/lib/tls/* $out/lib
          rmdir $out/lib/tls
        '';
      };
  }
)
