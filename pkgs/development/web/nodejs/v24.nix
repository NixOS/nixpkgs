{
  lib,
  stdenv,
  buildPackages,
  callPackage,
  fetchpatch2,
  openssl,
  python3,
}:

let
  buildNodejs = callPackage ./nodejs.nix (
    {
      inherit openssl;
      python = python3;
    }
    // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
      # libcxx21 makes FD tracking unreliable on Darwin. Pinning to libcxx20:
      stdenv = buildPackages.llvmPackages_20.libcxxStdenv;
    }
  );

  gypPatches =
    if stdenv.buildPlatform.isDarwin then
      [
        ./gyp-patches-set-fallback-value-for-CLT-darwin.patch
      ]
    else
      [ ];
in
buildNodejs {
  version = "24.24.0";
  sha256 = "8ee4652b61182ed3770d20d2d2e3ac9cdab571328ebd3f0289359ae2392fbbdd";
  patches =
    (lib.optional (!(stdenv.hostPlatform.emulatorAvailable buildPackages)) (fetchpatch2 {
      url = "https://raw.githubusercontent.com/buildroot/buildroot/2f0c31bffdb59fb224387e35134a6d5e09a81d57/package/nodejs/nodejs-src/0003-include-obj-name-in-shared-intermediate.patch";
      hash = "sha256-3g4aS+NmmUYNOYRNc6UMJKYoaTlpP5Knt9UHegx+o0Y=";
    }))
    # hack around an i686 build failure
    ++ lib.optional stdenv.hostPlatform.isi686 ./disable-avx2.diff
    ++ lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform && stdenv.hostPlatform.isFreeBSD) [
      # This patch is concerning.
      # https://github.com/nodejs/node/issues/54576
      # It is only supposed to affect clang >= 17, but I'm seeing it on clang 19.
      # I'm keeping the predicate for this patch pretty strict out of caution,
      # so if you see the error it's supposed to prevent, feel free to loosen it.
      (fetchpatch2 {
        url = "https://raw.githubusercontent.com/rubyjs/libv8-node/62476a398d4c9c1a670240a3b070d69544be3761/patch/v8-no-assert-trivially-copyable.patch";
        hash = "sha256-hSTLljmVzYmc3WAVeRq9EPYluXGXFeWVXkykufGQPVw=";
      })
    ]
    ++ [
      ./configure-armv6-vfpv2.patch
      ./node-npm-build-npm-package-logic.patch
      ./use-correct-env-in-tests.patch
      ./bin-sh-node-run-v22.patch
      ./use-nix-codesign.patch

      # TODO: remove once upstream has caught up with updated libuv support
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/62b471723d60845d6f094a41348d59d59faf4246.patch?full_index=1";
        hash = "sha256-SotZ/fjslQLIqJ5z5bUFCZ2t+tD3tuGLLK/rN29auYo=";
      })
      # TODO: remove once upstream has caught up with updated histogram support
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/9f57d91e42c7400cf0a5d22ea2aface1e9077531.patch?full_index=1";
        hash = "sha256-9mDytOz3MLHr/yUMmGELN6lp4PWrq5KqpfjyYejYjBQ=";
        excludes = [ "deps/*" ];
      })
    ]
    ++ gypPatches
    ++ lib.optionals (!stdenv.buildPlatform.isDarwin) [
      # test-icu-env is failing without the reverts
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/869d0cbca3b0b5e594b3254869a34d549664e089.patch?full_index=1";
        hash = "sha256-BBBShQwU20TSY8GtPehQ9i3AH4ZKUGIr8O0bRsgrpNo=";
        revert = true;
      })
    ]
    ++ lib.optionals stdenv.hostPlatform.is32bit [
      # see: https://github.com/nodejs/node/issues/58458
      ./v24-32bit.patch
    ];
}
