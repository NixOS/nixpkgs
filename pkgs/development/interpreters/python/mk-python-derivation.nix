# Generic builder.

{
  lib,
  config,
  python,
  # Allow passing in a custom stdenv to buildPython*.override
  stdenv,
  wrapPython,
  unzip,
  ensureNewerSourcesForZipFilesHook,
  # Whether the derivation provides a Python module or not.
  toPythonModule,
  namePrefix,
  nix-update-script,
  setuptools,
  pypaBuildHook,
  pypaInstallHook,
  pythonCatchConflictsHook,
  pythonImportsCheckHook,
  pythonMetadataCheckHook,
  pythonNamespacesHook,
  pythonOutputDistHook,
  pythonRelaxBuildSystemHook,
  pythonRelaxDepsHook,
  pythonRemoveBinBytecodeHook,
  pythonRemoveTestsDirHook,
  pythonRuntimeDepsCheckHook,
  setuptoolsBuildHook,
  wheelUnpackHook,
  eggUnpackHook,
  eggBuildHook,
  eggInstallHook,
}:

let
  inherit (builtins) unsafeGetAttrPos warn;
  inherit (lib)
    all
    concatMapStrings
    elem
    fixedWidthString
    flip
    getName
    hasSuffix
    isBool
    max
    optional
    optionalString
    optionals
    removePrefix
    seq
    stringLength
    ;

  buildIsHost = lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform;
  pythonAtLeast33 = python.pythonAtLeast "3.3";

  leftPadName =
    name: against:
    let
      len = max (stringLength name) (stringLength against);
    in
    fixedWidthString len " " name;

  hasZipSuffix = hasSuffix "zip";

  isPythonModule =
    drv:
    # all pythonModules have the pythonModule attribute
    drv ? pythonModule
    # Some pythonModules are turned in to a pythonApplication by setting the field to false
    && (!isBool drv.pythonModule);

  isMismatchedPython = drv: drv.pythonModule != python;

  withDistOutput' = flip elem [
    "pyproject"
    "setuptools"
    "wheel"
  ];

  isBootstrapInstallPackage' = flip elem [
    "flit-core"
    "installer"
  ];

  isBootstrapPackage' = flip elem [
    "build"
    "packaging"
    "pyproject-hooks"
    "wheel"
  ];

  isSetuptoolsDependency' = flip elem [
    "setuptools"
    "wheel"
  ];

  bootstrappedPypaBuildHook = pypaBuildHook.override {
    inherit (python.pythonOnBuildForHost.pkgs.bootstrap) build;
    wheel = null;
  };
  bootstrappedPypaInstallHook = pypaInstallHook.override {
    inherit (python.pythonOnBuildForHost.pkgs.bootstrap) installer;
  };
  bootstrappedRuntimeDepsCheckHook = pythonRuntimeDepsCheckHook.override {
    inherit (python.pythonOnBuildForHost.pkgs.bootstrap) packaging;
  };

  # By creating these lists in a higher scope, we prevent the need to allocate
  # them for every individual python package
  defaultNativeBuildInputs = [
    python
    wrapPython
    ensureNewerSourcesForZipFilesHook # move to wheel installer (pip) or builder (setuptools, flit, ...)?
    pythonRemoveTestsDirHook
  ];
  repropagatedPython = [
    python
  ];
  catchConflictHooks = [
    pythonCatchConflictsHook
  ];
  relaxBuildSystemHooks = [
    pythonRelaxBuildSystemHook
  ];
  relaxDepsHooks = [
    pythonRelaxDepsHook
  ];
  removeBytecodeHooks = [
    pythonRemoveBinBytecodeHook
  ];
  zipInputs = [
    unzip
  ];
  setupToolsFormatHooks = [
    setuptoolsBuildHook
  ];
  pyprojectFormatHooks = [
    pypaBuildHook
    pythonRuntimeDepsCheckHook
  ];
  bootstrappedPyprojectFormatHooks = [
    bootstrappedPypaBuildHook
    bootstrappedRuntimeDepsCheckHook
  ];
  wheelFormatHooks = [
    wheelUnpackHook
    pythonRuntimeDepsCheckHook
  ];
  bootstrappedWheelFormatHooks = [
    wheelUnpackHook
    bootstrappedRuntimeDepsCheckHook
  ];
  eggFormatHooks = [
    eggUnpackHook
    eggBuildHook
    eggInstallHook
  ];
  pypaFormatHooks = [
    pypaInstallHook
  ];
  bootstrappedPypaFormatHooks = [
    bootstrappedPypaInstallHook
  ];
  importsCheckHooks = [
    pythonImportsCheckHook
  ];
  metadataCheckHooks = [
    pythonMetadataCheckHook
  ];
  namespaceHooks = [
    pythonNamespacesHook
  ];
  withDistHooks = [
    pythonOutputDistHook
  ];
in

lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;

  excludeDrvArgNames = [
    "disabled"
    "checkPhase"
    "checkInputs"
    "nativeCheckInputs"
    "doCheck"
    "doInstallCheck"
    "pyproject"
    "format"
    "dependencies"
    "optional-dependencies"
    "build-system"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      # Build-time dependencies for the package
      nativeBuildInputs ? [ ],

      # Run-time dependencies for the package
      buildInputs ? [ ],

      # Dependencies needed for running the checkPhase.
      # These are added to buildInputs when doCheck = true.
      checkInputs ? [ ],
      nativeCheckInputs ? [ ],

      # propagate build dependencies so in case we have A -> B -> C,
      # C can import package A propagated by B
      propagatedBuildInputs ? [ ],

      # Python module dependencies.
      # These are named after PEP-621.
      dependencies ? [ ],
      optional-dependencies ? { },

      # Python PEP-517 build systems.
      build-system ? [ ],

      # DEPRECATED: use propagatedBuildInputs
      pythonPath ? [ ],

      # Enabled to detect some (native)BuildInputs mistakes
      strictDeps ? true,

      outputs ? [ "out" ],

      # used to disable derivation, useful for specific python versions
      disabled ? false,

      # Raise an error if two packages are installed with the same name
      # TODO: For cross we probably need a different PYTHONPATH, or not
      # add the runtime deps until after buildPhase.
      catchConflicts ? (python.stdenv.hostPlatform == python.stdenv.buildPlatform),

      # Additional arguments to pass to the makeWrapper function, which wraps
      # generated binaries.
      makeWrapperArgs ? [ ],

      # Skip wrapping of python programs altogether
      dontWrapPythonPrograms ? false,

      # Don't use Pip to install a wheel
      # Note this is actually a variable for the pipInstallPhase in pip's setupHook.
      # It's included here to prevent an infinite recursion.
      dontUsePipInstall ? false,

      # Skip setting the PYTHONNOUSERSITE environment variable in wrapped programs
      permitUserSite ? false,

      # Remove bytecode from bin folder.
      # When a Python script has the extension `.py`, bytecode is generated
      # Typically, executables in bin have no extension, so no bytecode is generated.
      # However, some packages do provide executables with extensions, and thus bytecode is generated.
      removeBinBytecode ? true,

      # pyproject = true <-> format = "pyproject"
      # pyproject = false <-> format = "other"
      # https://github.com/NixOS/nixpkgs/issues/253154
      pyproject ? null,

      # Several package formats are supported.
      # "setuptools" : Install a common setuptools/distutils based package. This builds a wheel.
      # "wheel" : Install from a pre-compiled wheel.
      # "pyproject": Install a package using a ``pyproject.toml`` file (PEP517). This builds a wheel.
      # "egg": Install a package from an egg.
      # "other" : Provide your own buildPhase and installPhase.
      format ? null,

      meta ? { },

      doCheck ? true,

      __structuredAttrs ? true,

      ...
    }@attrs:

    let
      getFinalPassthru =
        attrName:
        finalAttrs.passthru.${attrName} or (
          let
            pos = unsafeGetAttrPos "passthru" finalAttrs;
          in
          throw (
            ''
              ${finalAttrs.name}: passthru.${attrName} missing after overrideAttrs overriding.
            ''
            + optionalString (pos != null) ''
              Last overridden at ${pos.file}:${toString pos.line}
            ''
          )
        );

      format' =
        assert (getFinalPassthru "pyproject" != null) -> (format == null);
        if getFinalPassthru "pyproject" != null then
          if getFinalPassthru "pyproject" then "pyproject" else "other"
        else if format != null then
          format
        else
          throw "${name} does not configure a `format`. To build with setuptools as before, set `pyproject = true` and `build-system = [ setuptools ]`.";

      withDistOutput = withDistOutput' format';

      validatePythonMatches =
        let
          throwMismatch =
            attrName: drv:
            let
              myName = "'${finalAttrs.name}'";
              theirName = "'${drv.name}'";
              optionalLocation =
                let
                  pos = unsafeGetAttrPos (if attrs ? pname then "pname" else "name") attrs;
                in
                optionalString (pos != null) " at ${pos.file}:${toString pos.line}:${toString pos.column}";
            in
            throw ''
              Python version mismatch in ${myName}:

              The Python derivation ${myName} depends on a Python derivation
              named ${theirName}, but the two derivations use different versions
              of Python:

                  ${leftPadName myName theirName} uses ${python}
                  ${leftPadName theirName myName} uses ${toString drv.pythonModule}

              Possible solutions:

                * If ${theirName} is a Python library, change the reference to ${theirName}
                  in the ${attrName} of ${myName} to use a ${theirName} built from the same
                  version of Python

                * If ${theirName} is used as a tool during the build, move the reference to
                  ${theirName} in ${myName} from ${attrName} to nativeBuildInputs

                * If ${theirName} provides executables that are called at run time, pass its
                  bin path to makeWrapperArgs:

                      makeWrapperArgs = [ "--prefix" "PATH" ":" (lib.makeBinPath [ ${getName drv} ]) ];

              ${optionalLocation}
            '';

          checkDrv =
            attrName: drv:
            if isPythonModule drv && isMismatchedPython drv then throwMismatch attrName drv else true;

        in
        attrName: inputs: seq (all (checkDrv attrName) inputs) inputs;

      isBootstrapInstallPackage = isBootstrapInstallPackage' (finalAttrs.pname or null);

      isBootstrapPackage = isBootstrapInstallPackage || isBootstrapPackage' (finalAttrs.pname or null);

      isSetuptoolsDependency = isSetuptoolsDependency' (finalAttrs.pname or null);

      name = namePrefix + attrs.name or "${finalAttrs.pname}-${finalAttrs.version}";
    in
    {
      inherit name;

      inherit catchConflicts;

      nativeBuildInputs =
        defaultNativeBuildInputs
        ++ optionals (
          # 1. When building a package that is also part of the bootstrap chain, we
          #    must ignore conflicts after installation, because there will be one with
          #    the package in the bootstrap.
          #
          # 2. When a package is a dependency of setuptools, we must ignore conflicts
          #    because the hook that checks for conflicts uses setuptools.
          finalAttrs.catchConflicts && !isBootstrapPackage && !isSetuptoolsDependency
        ) catchConflictHooks
        ++ optionals (
          finalAttrs.pythonRelaxBuildSystem or [ ] != [ ] || finalAttrs.pythonRemoveBuildSystem or [ ] != [ ]
        ) relaxBuildSystemHooks
        ++ optionals (
          finalAttrs.pythonRelaxDeps or [ ] != [ ] || finalAttrs.pythonRemoveDeps or [ ] != [ ]
        ) relaxDepsHooks
        ++ optionals removeBinBytecode removeBytecodeHooks
        ++ optionals (attrs ? src.name && hasZipSuffix attrs.src.name) zipInputs
        ++ (
          if format' == "setuptools" then
            setupToolsFormatHooks
          else if format' == "pyproject" then
            (if isBootstrapPackage then bootstrappedPyprojectFormatHooks else pyprojectFormatHooks)
          else if format' == "wheel" then
            (if isBootstrapPackage then bootstrappedWheelFormatHooks else wheelFormatHooks)
          else if format' == "egg" then
            eggFormatHooks
          else
            [ ]
        )
        ++ optionals (format' != "other") (
          if isBootstrapInstallPackage then bootstrappedPypaFormatHooks else pypaFormatHooks
        )
        # This is a test, however, it should be ran independent of the checkPhase and checkInputs
        ++ optionals buildIsHost importsCheckHooks
        ++ optionals (
          finalAttrs ? pname && finalAttrs ? version && !isBootstrapPackage && pyproject != false
        ) metadataCheckHooks
        # Optionally enforce PEP420 for python3
        ++ optionals pythonAtLeast33 namespaceHooks
        ++ optionals withDistOutput withDistHooks
        ++ nativeBuildInputs
        ++ getFinalPassthru "build-system";

      buildInputs = validatePythonMatches "buildInputs" (buildInputs ++ pythonPath);

      propagatedBuildInputs =
        validatePythonMatches "propagatedBuildInputs" (
          propagatedBuildInputs ++ getFinalPassthru "dependencies"
        )
        # we propagate python even for packages transformed with 'toPythonApplication'
        # this pollutes the PATH but avoids rebuilds
        # see https://github.com/NixOS/nixpkgs/issues/170887 for more context
        ++ repropagatedPython;

      __structuredAttrs =
        if attrs.__structuredAttrs or false then
          warn "Explicitly setting `__structuredAttrs = true;` for Python package ${name} is redundant" __structuredAttrs
        else
          __structuredAttrs;

      strictDeps =
        if attrs.strictDeps or false then
          warn "Explicitly setting `strictDeps = true;` for Python package ${name} is redundant" strictDeps
        else
          strictDeps;

      env = {
        LANG = "${if python.stdenv.hostPlatform.isDarwin then "en_US" else "C"}.UTF-8";
      }
      // (attrs.env or { });

      # Python packages don't have a checkPhase, only an installCheckPhase
      doCheck = false;
      doInstallCheck = attrs.doCheck or true;
      nativeInstallCheckInputs = nativeCheckInputs ++ attrs.nativeInstallCheckInputs or [ ];
      installCheckInputs = checkInputs ++ attrs.installCheckInputs or [ ];

      # If given use the specified checkPhase, otherwise use the setup hook.
      # Longer-term we should get rid of `checkPhase` and use `installCheckPhase`.
      ${if attrs ? checkPhase then "installCheckPhase" else null} = attrs.checkPhase;

      inherit dontWrapPythonPrograms;

      postFixup =
        optionalString (!finalAttrs.dontWrapPythonPrograms) ''
          wrapPythonPrograms
        ''
        + attrs.postFixup or "";

      # Python packages built through cross-compilation are always for the host platform.
      disallowedReferences = optionals (python.stdenv.hostPlatform != python.stdenv.buildPlatform) [
        python.pythonOnBuildForHost
      ];

      outputs = outputs ++ optional withDistOutput "dist";

      passthru = {
        inherit
          pyproject
          build-system
          dependencies
          optional-dependencies
          ;

        disabled = finalAttrs ? meta.problems.unsupportedPython;

        updateScript = nix-update-script { };
      }
      // attrs.passthru or { };

      meta = {
        # default to python's platforms
        platforms = python.meta.platforms;
        isBuildPythonPackage = python.meta.platforms;
      }
      // meta
      // {
        problems = meta.problems or { } // {
          ## Public meta.problems interface for all Python packages

          # Unsupported Python interpreter
          ${if meta ? problems.unsupportedPython then "unsupportedPython" else null} =
            meta.problems.unsupportedPython
            // {
              kind = "broken";
              message =
                meta.problems.unsupportedPython.message
                  or "${removePrefix namePrefix finalAttrs.name} not supported for interpreter ${python.executable}";
            };

          ## Implementation details, subject to changes (`buildPythonPackage-internal-*`)

          # Deprecated <pkg>.overridePythonPackage argument disabled (internal)
          # makeOverridablePythonPackage will specify this problem as { } when <pkg>.overridePythonAttrs overrides argument disabled;
          # fill its content here.
          ${
            if meta ? problems.buildPythonPackage-internal-disabled-overridePythonAttrs then
              "buildPythonPackage-internal-disabled-overridePythonAttrs"
            else
              null
          } =
            {
              kind = "broken";
              message =
                let
                  pos = unsafeGetAttrPos "disabled" attrs;
                  posString = lib.optionalString (pos != null) "At ${pos.file}:${toString pos.line}\n";
                in
                ''
                  ${finalAttrs.name}: Overriding argument `disabled` with `<pkg>.overridePythonAttrs` is deprecated.
                    Add/remove `meta.problems.unsupportedPython` instead.
                ''
                + posString;
            };

          # Any of enabledTest* is an empty list (internal)
          ${
            if
              # `enabledTestPaths` is the most common,
              # and then `enabledTests`,
              # `enabledTestMarks` being the least common.
              finalAttrs ? enabledTestPaths && finalAttrs.enabledTestPaths == [ ]
              || finalAttrs ? enabledTests && finalAttrs.enabledTests == [ ]
              || finalAttrs ? enabledTestMarks && finalAttrs.enabledTestMarks == [ ]
            then
              "buildPythonPackage-internal-enabledTests-empty"
            else
              null
          } =
            {
              kind = "broken";
              message = ''
                ${finalAttrs.name}: Unexpected empty list found in enabledTest* attributes:
              ''
              +
                # Cold path, use more compact expression.
                concatMapStrings
                  (
                    n:
                    let
                      pos = if attrs.${n} or null != [ ] then unsafeGetAttrPos n attrs else null;
                      posString = optionalString (pos != null) " at ${pos.file}:${toString pos.line}";
                    in
                    optionalString (finalAttrs.${n} or null == [ ]) "- ${n}${posString}\n"
                  )
                  [
                    "enabledTestMark"
                    "enabledTestPath"
                    "enabledTests"
                  ]
              + ''
                Defining these attributes as empty lists is ambiguous.
                To opt out from whitelisting, omit them, or set them as `null` when overriding.
              '';
            };

          # Deprecated pytestFlagsArray (internal)
          ${
            if
              finalAttrs ? pytestFlagsArray
              && finalAttrs.pytestFlagsArray != null
              && finalAttrs.pytestFlagsArray != [ ]
            then
              "buildPythonPackage-internal-pytestFlagsArray"
            else
              null
          } =
            {
              kind = "broken";
              message =
                let
                  pos =
                    if attrs ? pytestFlagsArray && attrs.pytestFlagsArray != null && attrs.pytestFlagsArray != [ ] then
                      unsafeGetAttrPos "pytestFlagsArray" attrs
                    else
                      null;
                  posString = optionalString (pos != null) " at ${pos.file}:${toString pos.line}";
                in
                ''
                  ${finalAttrs.name}: Deprecated argument pytestFlagsArray found${posString}
                    Use pytestFlags or (enabled|disabled)(TestPaths|Tests|TestMarks) instead.
                '';
            };

          # Deprecated unittestFlagsArray (internal)
          ${
            if
              finalAttrs ? unittestFlagsArray
              && finalAttrs.unittestFlagsArray != null
              && finalAttrs.unittestFlagsArray != [ ]
            then
              "buildPythonPackage-internal-unittestFlagsArray"
            else
              null
          } =
            {
              kind = "broken";
              message =
                let
                  pos =
                    if
                      attrs ? unittestFlagsArray && attrs.unittestFlagsArray != null && attrs.unittestFlagsArray != [ ]
                    then
                      unsafeGetAttrPos "unittestFlagsArray" attrs
                    else
                      null;
                  posString = optionalString (pos != null) " at ${pos.file}:${toString pos.line}";
                in
                ''
                  ${finalAttrs.name}: Deprecated argument unittestFlagsArray found${posString}
                    Use pytestFlags or (enabled|disabled)(TestPaths|Tests|TestMarks) instead.
                '';
            };

          # Deprecated argument stdenv (internal)
          ${if attrs ? stdenv then "buildPythonPackage-internal-stdenv" else null} = {
            kind = "broken";
            message =
              let
                pos = unsafeGetAttrPos "stdenv" attrs;
                posString = lib.optionalString (pos != null) " at ${pos.file}:${toString pos.line}";
              in
              ''
                ${finalAttrs.name}: Deprecated argument `stdenv` found${posString}
                  Override `stdenv` with `buildPythonPackage.override` or `buildPythonApplication.override` instead.
              '';
          };
        };
      };
    };

  # This derivation transformation function must be independent to `attrs`
  # for fixed-point arguments support in the future.
  transformDrv = toPythonModule;
}
