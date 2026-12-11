{
  lib,
  stdenv,
  buildPackages,
  callPackage,
  fetchpatch2,
  ...
}@args:

let
  buildNodejs = callPackage ./nodejs.nix args;

  gypPatches =
    if stdenv.buildPlatform.isDarwin then
      [
        ./gyp-patches-set-fallback-value-for-CLT-darwin.patch
      ]
    else
      [ ];
in
buildNodejs {
<<<<<<< HEAD
<<<<<<< HEAD
  version = "27.0.0-alpha.0.2.0";
  sha256 = "48b176e46d47bad76774a17bf5b5cb74651fe9dc80adbf60ecca8b4b7933592c";
=======
<<<<<<< HEAD
  version = "27.0.0-alpha.0.2.0";
  sha256 = "48b176e46d47bad76774a17bf5b5cb74651fe9dc80adbf60ecca8b4b7933592c";
=======
  version = "27.0.0-alpha.0.3.0";
  sha256 = "88f3eca2fff741d81d26eb11876b1e2979732b73d14ddac4dd6f8bf49e7d2eda";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "27.0.0-alpha.0.3.0";
  sha256 = "88f3eca2fff741d81d26eb11876b1e2979732b73d14ddac4dd6f8bf49e7d2eda";
=======
  version = "27.0.0-alpha.0.2.0";
  sha256 = "48b176e46d47bad76774a17bf5b5cb74651fe9dc80adbf60ecca8b4b7933592c";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  patches =
    (lib.optional (!(stdenv.hostPlatform.emulatorAvailable buildPackages)) (fetchpatch2 {
      url = "https://raw.githubusercontent.com/buildroot/buildroot/2f0c31bffdb59fb224387e35134a6d5e09a81d57/package/nodejs/nodejs-src/0003-include-obj-name-in-shared-intermediate.patch";
      hash = "sha256-3g4aS+NmmUYNOYRNc6UMJKYoaTlpP5Knt9UHegx+o0Y=";
    }))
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
    ]
    ++ gypPatches;
}
