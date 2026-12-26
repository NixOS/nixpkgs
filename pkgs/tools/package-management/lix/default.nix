{
  lib,
  config,
  makeScopeWithSplicing',
  generateSplicesForMkScope,
  aws-sdk-cpp,
  boehmgc,
  callPackage,
  fetchFromGitea,
  fetchpatch,
  rustPlatform,
  editline,
  ncurses,
  clangStdenv,
  nixos-anywhere,
  nixpkgs-review,
  nixpkgs-reviewFull,
  nil,
  nix-direnv,
  nix-du,
  nix-fast-build,
  nix-prefetch-github,
  haskell,
  nix-serve-ng,
  nixos-rebuild,
  colmena,
  comma,
  nix-update,
  nix-update-script,
  nix-init,
  nixos-option,
  nurl,

  storeDir ? "/nix/store",
  stateDir ? "/nix/var",
  confDir ? "/etc",
}:
let
  lixFunctional2TimeoutPatch = fetchpatch {
    name = "lix-f2-increase-timeouts-and-max-worker-count.patch";
    url = "https://git.lix.systems/lix-project/lix/commit/c6d22874d6dffc9646279601ad546c1d78d9a409.patch";
    hash = "sha256-V6Q9XFsdla/OPwGPvAkb8mBisdfQbkaNKqpCfL3Tk4U=";
  };

  lixFunctional2Pytest92Patch = fetchpatch {
    name = "lix-f2-fix-pytest-92.patch";
    url = "https://git.lix.systems/lix-project/lix/commit/da597de8a20eb4f6d0030e5e3e6d684a251e4aaf.patch";
    hash = "sha256-FAt83q8aQ7N5sO0BcvvwH9iKiJ8VlS/kzH0Nbd/rt6Y=";
  };

  makeLixScope =
    {
      attrName,
      lix-args,
      # Starting with 2.93, `nix-eval-jobs` lives in the `lix` repository.
      nix-eval-jobs-args ? { inherit (lix-args) version src; },
    }:
    makeScopeWithSplicing' {
      otherSplices = generateSplicesForMkScope [
        "lixPackageSets"
        attrName
      ];
      f =
        self:
        lib.recurseIntoAttrs {
          inherit
            storeDir
            stateDir
            confDir
            ;

          boehmgc = boehmgc.override {
            enableLargeConfig = true;
            initialMarkStackSize = 1048576;
          };

          aws-sdk-cpp =
            (aws-sdk-cpp.override {
              apis = [
                "s3"
                "transfer"
              ];
              customMemoryManagement = false;
            }).overrideAttrs
              {
                # only a stripped down version is build which takes a lot less resources to build
                requiredSystemFeatures = [ ];
              };

          editline = editline.override {
            inherit ncurses;
            enableTermcap = true;
          };

          # NOTE: The `common-*.nix` helpers contain a top-level function which
          # takes the Lix source to build and version information. We use the
          # outer `callPackage` for that.
          #
          # That *returns* another function which takes the actual build
          # dependencies, and that uses the new scope's `self.callPackage` so
          # that `nix-eval-jobs` can be built against the correct `lix` version.
          lix = self.callPackage (callPackage ./common-lix.nix lix-args) {
            # gcc miscompiles coroutines at least until 13.2, possibly longer
            # do not remove this unless you are sure you (or your users) will not report
            # bugs to Lix upstream about GCC miscompilations.
            stdenv = clangStdenv;
          };

          nixos-anywhere = nixos-anywhere.override {
            nix = self.lix;
          };

          nixpkgs-review = nixpkgs-review.override {
            nix = self.lix;
          };

          # surprisingly nixpkgs-reviewFull.override { nix = self.lix; }
          # doesn't work, as the way nix-reviewFull is defined uses callPackage
          # which does it's own makeOverridable and hides the .override
          # from the derivation.
          nixpkgs-reviewFull = nixpkgs-reviewFull.override {
            nixpkgs-review = self.nixpkgs-review;
          };

          nil = nil.override {
            nix = self.lix;
          };

          nix-direnv = nix-direnv.override {
            nix = self.lix;
          };

          nix-du = nix-du.override {
            nix = self.lix;
          };

          nix-eval-jobs = self.callPackage (callPackage ./common-nix-eval-jobs.nix nix-eval-jobs-args) {
            stdenv = clangStdenv;
          };

          nix-fast-build = nix-fast-build.override {
            inherit (self) nix-eval-jobs;
          };

          nix-prefetch-github = nix-prefetch-github.override {
            nix = self.lix;
          };

          nix-serve-ng = lib.pipe (nix-serve-ng.override { nix = self.lix; }) [
            (haskell.lib.compose.enableCabalFlag "lix")
            (haskell.lib.compose.overrideCabal (drv: {
              # Resetting (previous) broken flag since it may be related to C++ Nix
              broken = false;
            }))
          ];

          nixos-rebuild = nixos-rebuild.override {
            nix = self.lix;
          };

          colmena = colmena.override {
            inherit (self) nix-eval-jobs;
          };

          comma = comma.override {
            nix = self.lix;
          };

          nix-update = nix-update.override {
            nix = self.lix;
            inherit (self) nixpkgs-review;
          };

          nix-init = nix-init.override {
            nix = self.lix;
            inherit (self) nurl;
          };

          nurl = nurl.override {
            nix = self.lix;
          };

          nixos-option = nixos-option.override {
            nix = self.lix;
          };
        };
    };

  removedMessage = version: ''
    Lix ${version} is now removed from this revision of Nixpkgs. Consider upgrading to stable or the latest version.

          If you notice a problem while upgrading disrupting your workflows which did not occur in version ${version}, please reach out to the Lix team.
  '';
in
lib.makeExtensible (
  self:
  {
    inherit makeLixScope;

    lix_2_96 = self.makeLixScope {
      attrName = "lix_2_96";

      lix-args = (import ./2.96.nix { inherit fetchFromGitea rustPlatform nix-update-script; }) // {
        patches = [
          ./lix-rs-tests-whole-archive.patch
          ./darwin-libcxx-nodiscard.patch
          lixFunctional2Pytest92Patch

          # this patch is not fetched and split into f1 and f2 parts
          # because 2.95 does not have the f2 test
          ./lix-f1-subjectaltname.patch
          ./lix-f2-subjectaltname.patch
        ];
      };
    };

    lix_2_95 = self.makeLixScope {
      attrName = "lix_2_95";

      lix-args = (import ./2.95.nix { inherit fetchFromGitea rustPlatform nix-update-script; }) // {
        patches = [
          lixFunctional2TimeoutPatch
          ./darwin-libcxx-nodiscard.patch
          lixFunctional2Pytest92Patch

          ./lix-f1-subjectaltname.patch
        ];
      };
    };

    git = self.makeLixScope {
      attrName = "git";

      lix-args = (import ./git.nix { inherit fetchFromGitea rustPlatform; }) // {
        patches = [
          ./lix-rs-tests-whole-archive.patch
          ./darwin-libcxx-nodiscard.patch
          lixFunctional2Pytest92Patch

          ./lix-f1-subjectaltname.patch
          ./lix-f2-subjectaltname.patch
        ];
      };
    };

    latest = self.lix_2_96;

    stable = self.lix_2_95;

    # Previously, `nix-eval-jobs` was not packaged here, so we export an
    # attribute with the previously-expected structure for compatibility. This
    # is also available (for now) as `pkgs.lixVersions`.
    renamedDeprecatedLixVersions =
      let
        mkAlias =
          version:
          lib.warnOnInstantiate "'lixVersions.${version}' has been renamed to 'lixPackageSets.${version}.lix'"
            self.${version}.lix;
      in
      lib.dontRecurseIntoAttrs {
        # NOTE: Do not add new versions of Lix here.
        stable = mkAlias "stable";
        latest = mkAlias "latest";
      }
      // lib.optionalAttrs config.allowAliases {
        # Legacy removed versions. We keep their aliases until the lixPackageSets one is dropped.
        lix_2_90 = mkAlias "lix_2_90";
        lix_2_91 = mkAlias "lix_2_91";
      };
  }
  // lib.optionalAttrs config.allowAliases {
    # Removed versions.
    # When removing a version, add an alias with a date attached to it so we can clean it up after a while.
    lix_2_90 = throw (removedMessage "2.90"); # added in 2025-09-11
    lix_2_91 = throw (removedMessage "2.91"); # added in 2025-09-11
    lix_2_92 = throw (removedMessage "2.92"); # added in 2025-09-11
    lix_2_93 = throw (removedMessage "2.93"); # added in 2026-04-19
    lix_2_94 = throw (removedMessage "2.94"); # added in 2026-10-04
  }
)
