/*
  This file composes a single bootstrapping stage of the Nix Packages
  collection. That is, it imports the functions that build the various
  packages, and calls them with appropriate arguments. The result is a set of
  all the packages in the Nix Packages collection for some particular platform
  for some particular stage.

  Default arguments are only provided for bootstrapping
  arguments. Normal users should not import this directly but instead
  import `pkgs/default.nix` or `default.nix`.
*/

let
  # An overlay to auto-call packages in ../by-name.
  # By defining it at the top of the file,
  # this value gets reused even if this file is imported multiple times,
  # thanks to Nix's import-value cache.
  autoCalledPackages = import ./by-name-overlay.nix ../by-name;
in

{
  ## Misc parameters kept the same for all stages
  ##

  # Utility functions, could just import but passing in for efficiency
  lib,

  # Use to reevaluate Nixpkgs
  nixpkgsFun,

  ## Other parameters
  ##

  # Either null or an object in the form:
  #
  #   {
  #     pkgsBuildBuild = ...;
  #     pkgsBuildHost = ...;
  #     pkgsBuildTarget = ...;
  #     pkgsHostHost = ...;
  #     # pkgsHostTarget skipped on purpose.
  #     pkgsTargetTarget ...;
  #   }
  #
  # These are references to adjacent bootstrapping stages. The more familiar
  # `buildPackages` and `targetPackages` are defined in terms of them. If null,
  # they are instead defined internally as the current stage. This allows us to
  # avoid expensive splicing. `pkgsHostTarget` is skipped because it is always
  # defined as the current stage.
  adjacentPackages,

  # The standard environment to use for building packages.
  stdenv,

  # `stdenv` without a C compiler. Passing in this helps avoid infinite
  # recursions, and may eventually replace passing in the full stdenv.
  stdenvNoCC ? stdenv.override {
    name = "${stdenv.name}-no-cc";
    cc = null;
    hasCC = false;
    # Darwin doesn’t need an SDK in `stdenvNoCC`.  Dropping it shrinks the closure
    # size down from ~1 GiB to ~83 MiB, which is a considerable reduction.
    ${if stdenv.hostPlatform.isDarwin then "extraBuildInputs" else null} = [ ];
  },

  # This is used because stdenv replacement and the stdenvCross do benefit from
  # the overridden configuration provided by the user, as opposed to the normal
  # bootstrapping stdenvs.
  allowCustomOverrides,

  # Non-GNU/Linux OSes are currently "impure" platforms, with their libc
  # outside of the store.  Thus, GCC, GFortran, & co. must always look for files
  # in standard system directories (/usr/include, etc.)
  noSysDirs ?
    stdenv.buildPlatform.system != "x86_64-solaris"
    && stdenv.buildPlatform.system != "x86_64-kfreebsd-gnu",

  # The configuration attribute set
  config,

  # A list of overlays (Additional `self: super: { .. }` customization
  # functions) to be fixed together in the produced package set
  overlays,
}@args:

let
  stdenvAdapters =
    self: super:
    let
      res = import ../stdenv/adapters.nix {
        inherit lib config;
        pkgs = self;
      };
    in
    res
    // {
      stdenvAdapters = res;
    };

  trivialBuilders =
    self: super:
    import ../build-support/trivial-builders {
      inherit lib;
      inherit (self) config;
      inherit (self) runtimeShell stdenv stdenvNoCC;
      inherit (self.pkgsBuildHost) jq shellcheck-minimal lndir;
    };

  stdenvBootstappingAndPlatforms =
    self: super:
    let
      withFallback =
        thisPkgs:
        (if adjacentPackages == null then self else thisPkgs) // { recurseForDerivations = false; };
    in
    {
      # Here are package sets of from related stages. They are all in the form
      # `pkgs{theirHost}{theirTarget}`. For example, `pkgsBuildHost` means their
      # host platform is our build platform, and their target platform is our host
      # platform. We only care about their host/target platforms, not their build
      # platform, because the former two alone affect the interface of the
      # final package; the build platform is just an implementation detail that
      # should not leak.
      pkgsBuildBuild = withFallback adjacentPackages.pkgsBuildBuild;
      pkgsBuildHost = withFallback adjacentPackages.pkgsBuildHost;
      pkgsBuildTarget = withFallback adjacentPackages.pkgsBuildTarget;
      pkgsHostHost = withFallback adjacentPackages.pkgsHostHost;
      pkgsHostTarget = self // {
        recurseForDerivations = false;
      }; # always `self`
      pkgsTargetTarget = withFallback adjacentPackages.pkgsTargetTarget;

      # Older names for package sets. Use these when only the host platform of the
      # package set matter (i.e. use `buildPackages` where any of `pkgsBuild*`
      # would do, and `targetPackages` when any of `pkgsTarget*` would do (if we
      # had more than just `pkgsTargetTarget`).)
      buildPackages = self.pkgsBuildHost;
      pkgs = self.pkgsHostTarget;
      targetPackages = self.pkgsTargetTarget;

      inherit stdenv stdenvNoCC;
    };

  splice = self: super: import ./splice.nix lib self (adjacentPackages != null);

  allPackages =
    self: super:
    let
      res = import ./all-packages.nix {
        inherit
          lib
          noSysDirs
          config
          overlays
          ;
      } self;

      conflictingAttrs = lib.intersectAttrs res super;
    in
    assert lib.assertMsg (conflictingAttrs == { })
      "The following attributes were defined both in `pkgs/top-level/all-packages.nix` and elsewhere, most likely in `pkgs/by-name/`: ${lib.concatStringsSep ", " (lib.attrNames conflictingAttrs)}";
    res;

  aliases = self: super: lib.optionalAttrs config.allowAliases (import ./aliases.nix lib self super);

  variants =
    self: super:
    lib.optionalAttrs config.allowVariants (
      import ./variants.nix {
        inherit
          lib
          nixpkgsFun
          musl
          stdenv
          overlays
          ;
      } self super
    );

  # stdenvOverrides is used to avoid having multiple of versions
  # of certain dependencies that were used in bootstrapping the
  # standard environment.
  stdenvOverrides = self: super: (super.stdenv.overrides or (_: _: { })) self super;

  # Allow packages to be overridden globally via the `packageOverrides'
  # configuration option, which must be a function that takes `pkgs'
  # as an argument and returns a set of new or overridden packages.
  # The `packageOverrides' function is called with the *original*
  # (un-overridden) set of packages, allowing packageOverrides
  # attributes to refer to the original attributes (e.g. "foo =
  # ... pkgs.foo ...").
  configOverrides =
    self: super:
    lib.optionalAttrs allowCustomOverrides ((config.packageOverrides or (super: { })) super);

  # Convenience attributes for instantitating package sets. Each of
  # these will instantiate a new version of allPackages. Currently the
  # following package sets are provided:
  #
  # - pkgsCross.<system> where system is a member of lib.systems.examples
  # - pkgsMusl
  # - pkgsi686Linux
  # NOTE: add new non-critical package sets to "pkgs/top-level/variants.nix"
  otherPackageSets = self: super: {
    # This maps each entry in lib.systems.examples to its own package
    # set. Each of these will contain all packages cross compiled for
    # that target system. For instance, pkgsCross.raspberryPi.hello,
    # will refer to the "hello" package built for the ARM6-based
    # Raspberry Pi.
    pkgsCross = lib.mapAttrs (n: crossSystem: nixpkgsFun { inherit crossSystem; }) lib.systems.examples;

    # All packages built for i686 Linux.
    # Used by wine, firefox with debugging version of Flash, ...
    pkgsi686Linux =
      let
        isSupported = stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86;
      in
      if !config.allowAliases || isSupported then
        nixpkgsFun {
          overlays = [
            (self': super': {
              pkgsi686Linux = super';
              # Overrides pkgsi686Linux.stdenv.mkDerivation to produce only broken derivations,
              # when used on a non x86_64-linux platform in CI.
              # TODO: Remove this, once pkgsi686Linux can become a variant.
              ${if !isSupported then "stdenv" else null} = super'.stdenv // {
                mkDerivation =
                  args:
                  (super'.stdenv.mkDerivation args).overrideAttrs (prevAttrs: {
                    meta = prevAttrs.meta or { } // {
                      broken = true;
                    };
                  });
              };
            })
          ]
          ++ overlays;
          ${if stdenv.hostPlatform == stdenv.buildPlatform then "localSystem" else "crossSystem"} = {
            config =
              if isSupported then
                lib.systems.parse.tripleFromSystem (
                  stdenv.hostPlatform.parsed
                  // {
                    cpu = lib.systems.parse.cpuTypes.i686;
                  }
                )
              else
                "i686-unknown-linux-gnu";
          };
        }
      else
        throw "i686 Linux package set can only be used with the x86 family.";

    # If already linux: the same package set unaltered
    # Otherwise, return a natively built linux package set for the current cpu architecture string.
    # (ABI and other details will be set to the default for the cpu/os pair)
    pkgsLinux =
      if stdenv.hostPlatform.isLinux then
        self
      else
        nixpkgsFun {
          localSystem = lib.systems.elaborate "${stdenv.hostPlatform.parsed.cpu.name}-linux";
        };

    # Extend the package set with zero or more overlays. This preserves
    # preexisting overlays. Prefer to initialize with the right overlays
    # in one go when calling Nixpkgs, for performance and simplicity.
    appendOverlays =
      extraOverlays:
      if extraOverlays == [ ] then
        self.__splicedPackages
      else
        nixpkgsFun { overlays = args.overlays ++ extraOverlays; };

    # NOTE: each call to extend causes a full nixpkgs rebuild, adding ~130MB
    #       of allocations. DO NOT USE THIS IN NIXPKGS.
    #
    # Extend the package set with a single overlay. This preserves
    # preexisting overlays. Prefer to initialize with the right overlays
    # in one go when calling Nixpkgs, for performance and simplicity.
    # Prefer appendOverlays if used repeatedly.
    extend = f: self.appendOverlays [ f ];

    # Fully static packages.
    # Currently uses Musl on Linux (couldn’t get static glibc to work).
    pkgsStatic = nixpkgsFun {
      overlays = [
        (
          self': super':
          {
            pkgsStatic = super';
          }
          // lib.optionalAttrs super'.stdenv.hostPlatform.isMusl {
            pkgsMusl = super';
          }
        )
      ]
      ++ overlays;
      crossSystem = lib.optionalAttrs stdenv.hostPlatform.isLinux musl.toolchain // {
        isStatic = true;
        config =
          if stdenv.hostPlatform.isLinux then
            musl.system.config
          else
            lib.systems.parse.tripleFromSystem stdenv.hostPlatform.parsed;
        gcc =
          lib.optionalAttrs (stdenv.hostPlatform.system == "powerpc64-linux") { abi = "elfv2"; }
          // stdenv.hostPlatform.gcc or { };
      };
    };
  };

  musl =
    let
      inherit (stdenv) hostPlatform;
      keepToolchain = hostPlatform.isGnu || hostPlatform.isMusl;
      compilers = lib.filter (name: hostPlatform.${name} or false) [
        "useLLVM"
        "useZig"
        "useArocc"
        "useGccNG"
      ];
    in
    {
      system.config = lib.systems.parse.tripleFromSystem (
        lib.systems.parse.mkMuslSystem hostPlatform.parsed
      );

      # The native Linux bootstrap uses GCC and BFD.
      toolchain = lib.optionalAttrs (
        keepToolchain && (compilers != [ ] || hostPlatform.linker != "bfd")
      ) (lib.getAttrs ([ "linker" ] ++ compilers) hostPlatform);
    };

  # Replaces the attributes in config.attrPathsDisallowedForInternalUse with aborts.
  # Not warnings because those wouldn't give a backtrace, which is important for debugging
  # Not throws because those would be ignored by nix-env, which is what CI uses to evaluate everything
  # See also ./default.nix, which removes these attributes entirely from the end result
  internallyDisallowedAttrPathsOverlay =
    final: prev:
    # Generally only set by CI, don't want to cause a performance hit for users
    if config.attrPathsDisallowedForInternalUse == [ ] then
      { }
    else
      let
        # Abort only when this derivation, or one of its `outputs`, is instantiated.
        # That is, when a `drvPath`, `outPath`, or `shellPath` is evaluated.
        # Not to be confused with `lib.warnOnInstantiate`, which warns on much more than just instantiation.
        abortOnInstantiate =
          msg: drv:
          let
            paths = lib.filter (name: drv ? ${name}) [
              "drvPath"
              "outPath"
              "shellPath"
            ];
          in
          drv
          // lib.genAttrs paths (name: abort msg drv.${name})
          // lib.genAttrs (drv.outputs or [ ]) (name: abortOnInstantiate msg drv.${name})
          // {
            ${if lib.isFunction (drv.override or null) then "override" else null} =
              args: abortOnInstantiate msg (drv.override args);
            ${if lib.isFunction (drv.overrideAttrs or null) then "overrideAttrs" else null} =
              args: abortOnInstantiate msg (drv.overrideAttrs args);
          };
      in
      lib.updateManyAttrsByPath (map (
        { attrPath, reason }:
        {
          path = attrPath;
          update = abortOnInstantiate "${lib.showAttrPath attrPath} is disallowed from being used within Nixpkgs${
            lib.optionalString (reason != null) ", because ${reason}"
          }";
        }
      ) config.attrPathsDisallowedForInternalUse) prev;

  # The complete chain of package set builders, applied from top to bottom.
  # stdenvOverlays must be last as it brings package forward from the
  # previous bootstrapping phases which have already been overlaid.
  toFix = lib.foldl' (lib.flip lib.extends) (self: { }) (
    [
      stdenvBootstappingAndPlatforms
      stdenvAdapters
      trivialBuilders
      splice
      autoCalledPackages
      allPackages
      otherPackageSets
      aliases
      variants
      configOverrides
      internallyDisallowedAttrPathsOverlay
    ]
    ++ overlays
    ++ [
      stdenvOverrides
    ]
  );

in
# Return the complete set of packages.
lib.fix toFix
