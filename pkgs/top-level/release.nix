/*
  This file defines the builds that constitute the Nixpkgs.
  Everything defined here ends up in the Nixpkgs channel.  Individual
  jobs can be tested by running:

  $ nix-build pkgs/top-level/release.nix -A <jobname>.<system>

  e.g.

  $ nix-build pkgs/top-level/release.nix -A coreutils.x86_64-linux
*/
{
  nixpkgs ? {
    outPath = (import ../../lib).cleanSource ../..;
    revCount = 1234;
    shortRev = "abcdef";
    revision = "0000000000000000000000000000000000000000";
  },
  system ? builtins.currentSystem,
  officialRelease ? false,
  # The platform doubles for which we build Nixpkgs.
  supportedSystems ? builtins.fromJSON (builtins.readFile ./release-supported-systems.json),
  # The platform triples for which we build bootstrap tools.
  bootstrapConfigs ? [
    "arm64-apple-darwin"
    "aarch64-unknown-linux-gnu"
    "aarch64-unknown-linux-musl"
    "i686-unknown-linux-gnu"
    "x86_64-unknown-linux-gnu"
    "x86_64-unknown-linux-musl"
    # we can uncomment that once our bootstrap tarballs are fixed
    #"x86_64-unknown-freebsd"
  ],
  # Strip most of attributes when evaluating to spare memory usage
  scrubJobs ? true,
  # Prefix to prepend for the aggregated channel blockers
  jobsetPrefix ? null,
  # Attributes passed to nixpkgs. Don't build packages marked as unfree.
  nixpkgsArgs ? {
    config = {
      allowAliases = false;
      allowUnfree = false;
      inHydra = true;
      recursionMode = "hydra";
      # Exceptional unsafe packages that we still build and distribute,
      # so users choosing to allow don't have to rebuild them every time.
      permittedInsecurePackages = [
        "kanidm_1_11-1.11.2"
        "kanidmWithSecretProvisioning_1_11-1.11.2"
        "olm-3.2.16" # see PR #347899
<<<<<<< HEAD
<<<<<<< HEAD
        "kanidm_1_10-1.10.5"
        "kanidmWithSecretProvisioning_1_10-1.10.5"
=======
<<<<<<< HEAD
        "kanidm_1_10-1.10.5"
        "kanidmWithSecretProvisioning_1_10-1.10.5"
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        "kanidm_1_10-1.10.5"
        "kanidmWithSecretProvisioning_1_10-1.10.5"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      ];
    };

    __allowFileset = false;
  },

  # This flag, if set to true, will inhibit the use of `mapTestOn`
  # and `release-lib.packagePlatforms`.  Generally, it causes the
  # resulting tree of attributes to *not* have a ".${system}"
  # suffixed upon every job name like Hydra expects.
  #
  # This flag exists mainly for use by ci/eval/attrpaths.nix; see
  # that file for full details.  The exact behavior of this flag
  # may change; it should be considered an internal implementation
  # detail of ci/eval.
  attrNamesOnly ? false,
}:

let
  release-lib = import ./release-lib.nix {
    inherit
      supportedSystems
      scrubJobs
      nixpkgsArgs
      system
      ;
  };

  inherit (release-lib) mapTestOn pkgs;

  inherit (release-lib.lib)
    concatLists
    concatMap
    filter
    genAttrs
    hasInfix
    hasSuffix
    id
    ;

  inherit (builtins) isNull;

  inherit (release-lib.lib.attrsets) unionOfDisjoint;

  prefixJob = x: "${if isNull jobsetPrefix then "" else "${jobsetPrefix}."}${x}";
  onSupported = x: map (system: prefixJob "${x}.${system}") supportedSystems;
  onSupportedLinux =
    x: map (system: prefixJob "${x}.${system}") (filter (hasSuffix "-linux") supportedSystems);
  onSupportedDarwin =
    x: map (system: prefixJob "${x}.${system}") (filter (hasSuffix "-darwin") supportedSystems);

  nonPackageJobs = {
    tarball = import ./make-tarball.nix {
      inherit
        pkgs
        nixpkgs
        officialRelease
        ;
    };

    release-checks = import ./nixpkgs-basic-release-checks.nix {
      inherit pkgs nixpkgs supportedSystems;
    };

    manual = pkgs.nixpkgs-manual.override { inherit nixpkgs; };
    metrics = import ./metrics.nix { inherit pkgs nixpkgs; };

    tested = pkgs.releaseTools.aggregate {
      name = "nixpkgs-${jobs.tarball.version}";
      meta.description = "Release-critical builds for the Nixpkgs unstable channel";
      constituents = concatLists [
        [
          # Published nixpkgs
          (prefixJob "tarball")
          # Sanity
          (prefixJob "release-checks")
          # Hydra Debuging
          (prefixJob "metrics")
          # Docs
          (prefixJob "manual")
        ]
        # Bootstrapping
        (concatMap (config: [
          (prefixJob "stdenvBootstrapTools.${config}.build")
          (prefixJob "stdenvBootstrapTools.${config}.test")
        ]) bootstrapConfigs)

        # Lib
        (onSupported "tests.lib-tests")
        (onSupported "tests.pkgs-lib.formats-tests")

        # Core
        (onSupported "stdenv")
        (onSupported "nix")
        (onSupported "git")

        # Depends on packages that need to be built on Linux
        (onSupportedDarwin "darwin.linux-builder")
        (onSupportedDarwin "darwin.linux-builder-vz")

        # Basic Language support
        (onSupported "cargo")
        (onSupported "go")
        (onSupported "python3")

        # Linux Kernel
        (onSupportedLinux "linux")

        # Docs
        (onSupported "pandoc")

        # Needed for support
        (onSupported "nix-info")
        (onSupported "nix-info-tested")

        # Default Browser
        (onSupportedLinux "firefox-unwrapped")

        # Default Editor
        (onSupported "nano")

        # Sanity check for GTK
        (onSupported "inkscape")

        # Sanity check for QT
        (onSupported "audacity")
      ];
    };

    stdenvBootstrapTools = genAttrs bootstrapConfigs (
      config:
      if hasInfix "-linux-" config then
        let
          bootstrap = import ../stdenv/linux/make-bootstrap-tools.nix {
            pkgs = import ../.. {
              localSystem = { inherit config; };
            };
          };
        in
        {
          inherit (bootstrap) build test;
        }
      else if hasSuffix "-darwin" config then
        let
          bootstrap = import ../stdenv/darwin/make-bootstrap-tools.nix {
            localSystem = { inherit config; };
          };
        in
        {
          # Lightweight distribution and test
          inherit (bootstrap) build test;
          # Test a full stdenv bootstrap from the bootstrap tools definition
          # TODO: Re-enable once the new bootstrap-tools are in place.
          #inherit (bootstrap.test-pkgs) stdenv;
        }
      else if hasSuffix "-freebsd" config then
        let
          bootstrap = import ../stdenv/freebsd/make-bootstrap-tools.nix {
            pkgs = import ../.. {
              localSystem = { inherit config; };
            };
          };
        in
        {
          inherit (bootstrap) build; # test does't exist yet
        }
      else
        abort "No bootstrap implementation for system: ${config}"
    );
  };

  # Do not allow attribute collision between jobs inserted in
  # 'nonPackageAttrs' and jobs pulled in from 'pkgs'.
  # Conflicts usually cause silent job drops like in
  #   https://github.com/NixOS/nixpkgs/pull/182058
  jobs =
    let
      packagePlatforms = release-lib.recursiveMapPackages (
        if attrNamesOnly then id else release-lib.getPlatforms
      );
      packageJobs = packagePlatforms pkgs // {
        # Build selected packages (HLS) for multiple Haskell compilers to rebuild
        # the cache after a staging merge
        haskell = packagePlatforms pkgs.haskell // {
          packages =
            genAttrs
              [
                "ghc96"
                "ghc98"
                "ghc910"
                "ghc912"
              ]
              (compilerName: {
                inherit (packagePlatforms pkgs.haskell.packages.${compilerName})
                  haskell-language-server
                  ;
              });
        };

        pkgsLLVM.stdenv = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        pkgsArocc.stdenv = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        pkgsZig.stdenv = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        pkgsMusl.stdenv = [
          "x86_64-linux"
          "aarch64-linux"
        ];
        pkgsStatic.stdenv = [
          "x86_64-linux"
          "aarch64-linux"
        ];

        pkgsRocm = pkgs.rocmPackages.meta.release-packagePlatforms;
      };
      mapTestOn-packages = if attrNamesOnly then packageJobs else mapTestOn packageJobs;
    in
    unionOfDisjoint nonPackageJobs mapTestOn-packages;

in
jobs
