# The `splicedPackages' package set, and its use by `callPackage`
#
# The `buildPackages` pkg set is a new concept, and the vast majority package
# expression (the other *.nix files) are not designed with it in mind. This
# presents us with a problem with how to get the right version (build-time vs
# run-time) of a package to a consumer that isn't used to thinking so cleverly.
#
# The solution is to splice the package sets together as we do below, so every
# `callPackage`d expression in fact gets both versions. Each derivation (and
# each derivation's outputs) consists of the run-time version, augmented with
# a `__spliced.buildHost` field for the build-time version, and
# `__spliced.hostTarget` field for the run-time version.
#
# For performance reasons, rather than uniformally splice in all cases, we only
# do so when `pkgs` and `buildPackages` are distinct. The `actuallySplice`
# parameter there the boolean value of that equality check.
lib: pkgs: actuallySplice:

let
  inherit (lib.customisation) mapCrossIndex renameCrossIndexFrom;
  inherit (lib) mapAttrs;

  spliceReal =
    inputs:
    let
      mash =
        # Other pkgs sets
        inputs.buildBuild
        // inputs.buildTarget
        // inputs.hostHost
        // inputs.targetTarget
        # The same pkgs sets one probably intends
        // inputs.buildHost
        // inputs.hostTarget;
      merge =
        name: defaultValue:
        let
          # `or {}` is for the non-derivation attsert splicing case, where `{}` is the identity.
          value' = mapCrossIndex (x: x.${name} or { }) inputs;

          augmentedValue = defaultValue // {
            __spliced = lib.filterAttrs (k: v: inputs.${k} ? ${name}) value';
          };
          # Get the set of outputs of a derivation. If one derivation fails to
          # evaluate we don't want to diverge the entire splice, so we fall back
          # on {}
          tryGetOutputs =
            value0:
            let
              inherit (builtins.tryEval value0) success value;
            in
            getOutputs (lib.optionalAttrs success value);
          getOutputs =
            value: lib.genAttrs (value.outputs or (lib.optional (value ? out) "out")) (output: value.${output});
          outputNames = defaultValue.outputs or (lib.optional (defaultValue ? out) "out");
          outputSplice = spliceReal (
            mapCrossIndex tryGetOutputs value' // { hostTarget = getOutputs value'.hostTarget; }
          );
        in
        # The derivation along with its outputs, which we recur
        # on to splice them together.
        if lib.isDerivation defaultValue then
          augmentedValue // lib.genAttrs outputNames (out: outputSplice.${out})
        else if lib.isAttrs defaultValue then
          spliceReal value'
        else
          # Don't be fancy about non-derivations. But we could have used used
          # `__functor__` for functions instead.
          defaultValue;
    in
    mapAttrs merge mash;

  splicePackages =
    {
      pkgsBuildBuild,
      pkgsBuildHost,
      pkgsBuildTarget,
      pkgsHostHost,
      pkgsHostTarget,
      pkgsTargetTarget,
    }@args:
    if actuallySplice then spliceReal (renameCrossIndexFrom "pkgs" args) else pkgsHostTarget;

  splicedPackages =
    splicePackages {
      inherit (pkgs)
        pkgsBuildBuild
        pkgsBuildHost
        pkgsBuildTarget
        pkgsHostHost
        pkgsHostTarget
        pkgsTargetTarget
        ;
    }
    // {
      # These should never be spliced under any circumstances
      inherit (pkgs)
        pkgsBuildBuild
        pkgsBuildHost
        pkgsBuildTarget
        pkgsHostHost
        pkgsHostTarget
        pkgsTargetTarget
        buildPackages
        pkgs
        targetPackages
        ;
    };

  pkgsForCall = if actuallySplice then splicedPackages else pkgs;

in

{
  inherit splicePackages;

  # We use `callPackage' to be able to omit function arguments that can be
  # obtained from `pkgs` or `buildPackages`.
  # Use `newScope' for sets of packages in `pkgs' (see e.g. `gnome' below).
  callPackage = pkgs.newScope { };

  callPackages = lib.callPackagesWith pkgsForCall;

  newScope = extra: lib.callPackageWith (pkgsForCall // extra);

  pkgs = if actuallySplice then splicedPackages // { recurseForDerivations = false; } else pkgs;

  # prefill 2 fields of the function for convenience
  makeScopeWithSplicing = lib.makeScopeWithSplicing splicePackages pkgs.newScope;
  makeScopeWithSplicing' = lib.makeScopeWithSplicing' {
    inherit splicePackages;
    inherit (pkgs) newScope;
  };

  /**
    Build a spliced scope that has no attribute path in `pkgs`, such as one
    built by a `pkgs/by-name` package or defined outside nixpkgs.

    `makeScopeWithSplicing'` needs `otherSplices`: the same scope built in each
    adjacent package set (`pkgsBuildBuild`, `pkgsBuildHost`, and so on).
    This function builds them by calling `scope` once in every package set
    reachable from `pkgs`, and passing those results as `otherSplices`.

    # Inputs

    `scope`
    : A function or file that `callPackage` can call. It receives
      `otherSplices` and must pass it to `makeScopeWithSplicing'`.

    `args`
    : Extra arguments. Every package set receives the same `args`, so do not
      pass packages or other values taken from a particular package set.

    # Example

    ```nix
    # pkgs/by-name/fo/foo/package.nix
    { callScopeWithSplicing }:
    (callScopeWithSplicing ./scope.nix { }).foo

    # pkgs/by-name/fo/foo/scope.nix
    { makeScopeWithSplicing', otherSplices }:
    makeScopeWithSplicing' {
      inherit otherSplices;
      f = self: {
        foo = self.callPackage ./foo.nix { };
        foo-tools = self.callPackage ./foo-tools.nix { };
      };
    }
    ```
  */
  callScopeWithSplicing =
    let
      # The final cross stage's pkgsTargetTarget is a stub with only `stdenv`.
      isStage = stage: stage ? callPackage;

      adjacentOfStage = stage: {
        selfBuildBuild = stage.pkgsBuildBuild;
        selfBuildHost = stage.pkgsBuildHost;
        selfBuildTarget = stage.pkgsBuildTarget;
        selfHostHost = stage.pkgsHostHost;
        selfTargetTarget = stage.pkgsTargetTarget;
      };

      stages =
        let
          nodeOfStage = stage: {
            key = stage.stageId;
            inherit stage;
          };
        in
        # Compute a list of all stages reachable from `pkgs`. For each entry in
        # the array, `key` is `stage.stageId`.
        builtins.genericClosure {
          startSet = [ (nodeOfStage pkgs) ];
          operator =
            { stage, ... }:
            map nodeOfStage (lib.filter isStage (lib.attrValues (adjacentOfStage stage)));
        };
    in
    scope: args:
    let
      # Use `stages` to compute a memoized instance of `scope` per stage with
      # `otherSplices` as an argument.
      scopes = lib.listToAttrs (
        map (
          { key, stage }:
          let
            otherSplices = lib.mapAttrs (_: stage: lookupScopeForStage stage) (adjacentOfStage stage);
          in
          lib.nameValuePair (toString key) (stage.callPackage scope (args // { inherit otherSplices; }))
        ) stages
      );

      lookupScopeForStage = stage: if isStage stage then scopes.${toString stage.stageId} else { };
    in
    lookupScopeForStage pkgs;

  # generate 'otherSplices' for 'makeScopeWithSplicing'
  generateSplicesForMkScope =
    attrs:
    let
      split =
        X:
        [ X ]
        ++ (
          if builtins.isList attrs then
            attrs
          else if builtins.isString attrs then
            lib.splitString "." attrs
          else
            throw "generateSplicesForMkScope must be passed a list of string or string"
        );
      bad = throw "attribute should be found";
    in
    {
      selfBuildBuild = lib.attrByPath (split "pkgsBuildBuild") bad pkgs;
      selfBuildHost = lib.attrByPath (split "pkgsBuildHost") bad pkgs;
      selfBuildTarget = lib.attrByPath (split "pkgsBuildTarget") bad pkgs;
      selfHostHost = lib.attrByPath (split "pkgsHostHost") bad pkgs;
      selfHostTarget = lib.attrByPath (split "pkgsHostTarget") bad pkgs;
      selfTargetTarget = lib.attrByPath (split "pkgsTargetTarget") { } pkgs;
    };

  # Haskell package sets need this because they reimplement their own
  # `newScope`.
  __splicedPackages =
    if actuallySplice then splicedPackages // { recurseForDerivations = false; } else pkgs;
}
