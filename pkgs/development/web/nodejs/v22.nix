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
  version = "22.24.0";
  sha256 = "96126a642227a60dc2c2b30d8ded771141da9e126903618e6ce2a6ac6d452102";
  patches =
    (
      if (stdenv.hostPlatform.emulatorAvailable buildPackages) then
        [
          ./configure-emulator.patch
        ]
      else
        [
          (fetchpatch2 {
            url = "https://raw.githubusercontent.com/buildroot/buildroot/2f0c31bffdb59fb224387e35134a6d5e09a81d57/package/nodejs/nodejs-src/0003-include-obj-name-in-shared-intermediate.patch";
            hash = "sha256-3g4aS+NmmUYNOYRNc6UMJKYoaTlpP5Knt9UHegx+o0Y=";
          })
        ]
    )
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
    ++ gypPatches
    ++ [
      ./configure-armv6-vfpv2.patch
      ./node-npm-build-npm-package-logic.patch
      ./use-correct-env-in-tests.patch
      ./bin-sh-node-run-v22.patch
      ./use-nix-codesign.patch

      # TODO: remove when support for Ada 4.x has landed upstream
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/eb1a49b0aec9e05cbb59f093d38f0a92818b7de1.patch?full_index=1";
        hash = "sha256-LmLbsRZKkOGXzqDQxNrK/B8TGIrsr4pXIUEv3P6C9Sc=";
        excludes = [ "deps/*" ];
      })
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/064e2eee1ec7b17c4bc6e36befc2935eee80d0f7.patch?full_index=1";
        hash = "sha256-RcmWiTpWYwA952nNmhaiq4zw/iuVAXFnuTeuB6ltR1U=";
        includes = [ "test/fixtures/wpt/url/resources/urltestdata.json" ];
      })

      # Fix flaky test
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/441027af47d840c46f6ad649569a1ffec1e0f94d.patch?full_index=1";
        hash = "sha256-hVGyHfeyTV8yerfqxmM5dEsNg4tx2Lqv8QJcDWFHX+Y=";
        includes = [ "test/sequential/test-performance-eventloopdelay.js" ];
      })
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/87e8e8bbdec5f668f1499f92327caafd20e82187.patch?full_index=1";
        hash = "sha256-HQJVWicAHWS9AlPqHNg95V6BsCIIbUpOEpYGAqRuKRU=";
      })
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/d6be71567e7688531361f49d64f5cd85ec18585b.patch?full_index=1";
        hash = "sha256-l+t9vJRVIzk6q7UYvWYUN//dkqhlyLPTIsYopMsHfaY=";
      })
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isStatic) [
      # Fix builds with shared llhttp
      (fetchpatch2 {
        url = "https://github.com/nodejs/node/commit/ff3a028f8bf88da70dc79e1d7b7947a8d5a8548a.patch?full_index=1";
        hash = "sha256-LJcO3RXVPnpbeuD87fiJ260m3BQXNk3+vvZkBMFUz5w=";
      })
    ];
}
