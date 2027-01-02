{ lib }:

let
  inherit (lib)
    addErrorContext
    all
    any
    attrByPath
    attrNames
    attrValues
    catAttrs
    concatLists
    concatMap
    concatStringsSep
    elem
    elemAt
    filter
    foldl'
    functionArgs
    getAttrFromPath
    genericClosure
    genList
    head
    id
    init
    isAttrs
    isFunction
    oldestSupportedReleaseIsAtLeast
    isList
    isString
    last
    length
    mapAttrs
    mapAttrsToList
    min
    optional
    optionalAttrs
    optionalString
    pipe
    recursiveUpdate
    remove
    reverseList
    sort
    sortOn
    seq
    setAttrByPath
    substring
    take
    trace
    typeOf
    types
    unsafeGetAttrPos
    warn
    warnIf
    zipAttrs
    zipAttrsWith
    ;
  inherit (lib.options)
    mkOption
    showDefs
    showFiles
    showOption
    unknownModule
    ;
  inherit (lib.strings)
    isConvertibleWithToString
    levenshtein
    levenshteinAtMost
    ;

  catDisabled = catAttrs "disabled";
  catModules = catAttrs "module";
  catValues = catAttrs "value";
  catFiles = catAttrs "file";

  showDeclPrefix =
    loc: decl: prefix:
    " - option(s) with prefix `${showOption (loc ++ [ prefix ])}' in module `${decl._file}'";
  showRawDecls =
    loc: decls:
    concatStringsSep "\n" (
      sort (a: b: a < b) (concatMap (decl: map (showDeclPrefix loc decl) (attrNames decl.options)) decls)
    );

  /**
    Evaluate a list of modules, and return their `options` and `config`.
    Refer to [`lib.evalModules`](#module-system-lib-evalModules) in the Module System chapter.
  */
  evalModules =
    # Please think twice before adding to this argument list! The more
    # that is specified here instead of in the modules themselves the harder
    # it is to transparently move a set of modules to be a submodule of another
    # config (as the proper arguments need to be replicated at each call to
    # evalModules) and the less declarative the module set is.
    # Source for the documentation: doc/module-system/module-system.chapter.md
    evalModulesArgs@{
      modules,
      prefix ? [ ],
      # This should only be used for special arguments that need to be evaluated
      # when resolving module structure (like in imports). For everything else,
      # there's _module.args. If specialArgs.modulesPath is defined it will be
      # used as the base path for disabledModules.
      specialArgs ? { },
      # `class`:
      # A nominal type for modules. When set and non-null, this adds a check to
      # make sure that only compatible modules are imported.
      class ? null,
      # This would be remove in the future, Prefer _module.args option instead.
      args ? { },
      # This would be remove in the future, Prefer _module.check option instead.
      check ? true,
    }:
    let
      withWarnings =
        x:
        warnIf (evalModulesArgs ? args)
          "The args argument to evalModules is deprecated. Please set config._module.args instead."
          warnIf
          (evalModulesArgs ? check)
          "The check argument to evalModules is deprecated. Please set config._module.check instead."
          x;

      legacyModules =
        optional (evalModulesArgs ? args) {
          config = {
            _module.args = args;
          };
        }
        ++ optional (evalModulesArgs ? check) {
          config = {
            _module.check = mkDefault check;
          };
        };
      regularModules = modules ++ legacyModules;

      # This internal module declare internal options under the `_module'
      # attribute.  These options are fragile, as they are used by the
      # module system to change the interpretation of modules.
      #
      # When extended with extendModules or moduleType, a fresh instance of
      # this module is used, to avoid conflicts and allow chaining of
      # extendModules.
      internalModule = rec {
        _file = "lib/modules.nix";

        key = _file;

        options = {
          _module.args = mkOption {
            # Because things like `mkIf` are entirely useless for
            # `_module.args` (because there's no way modules can check which
            # arguments were passed), we'll use `lazyAttrsOf` which drops
            # support for that, in turn it's lazy in its values. This means e.g.
            # a `_module.args.pkgs = import (fetchTarball { ... }) {}` won't
            # start a download when `pkgs` wasn't evaluated.
            type = types.lazyAttrsOf types.raw;
            # Only render documentation once at the root of the option tree,
            # not for all individual submodules.
            # Allow merging option decls to make this internal regardless.
            ${
              if prefix == [ ] then
                null # unset => visible
              else
                "internal"
            } =
              true;
            # TODO: Change the type of this option to a submodule with a
            # freeformType, so that individual arguments can be documented
            # separately
            description = ''
              Additional arguments passed to each module in addition to ones
              like `lib`, `config`,
              and `pkgs`, `modulesPath`.

              This option is also available to all submodules. Submodules do not
              inherit args from their parent module, nor do they provide args to
              their parent module or sibling submodules. The sole exception to
              this is the argument `name` which is provided by
              parent modules to a submodule and contains the attribute name
              the submodule is bound to, or a unique generated name if it is
              not bound to an attribute.

              Some arguments are already passed by default, of which the
              following *cannot* be changed with this option:
              - {var}`lib`: The nixpkgs library.
              - {var}`config`: The results of all options after merging the values from all modules together.
              - {var}`options`: The options declared in all modules.
              - {var}`specialArgs`: The `specialArgs` argument passed to `evalModules`.
              - All attributes of {var}`specialArgs`

                Whereas option values can generally depend on other option values
                thanks to laziness, this does not apply to `imports`, which
                must be computed statically before anything else.

                For this reason, callers of the module system can provide `specialArgs`
                which are available during import resolution.

                For NixOS, `specialArgs` includes
                {var}`modulesPath`, which allows you to import
                extra modules from the nixpkgs package tree without having to
                somehow make the module aware of the location of the
                `nixpkgs` or NixOS directories.
                ```
                { modulesPath, ... }: {
                  imports = [
                    (modulesPath + "/profiles/minimal.nix")
                  ];
                }
                ```

              For NixOS, the default value for this option includes at least this argument:
              - {var}`pkgs`: The nixpkgs package set according to
                the {option}`nixpkgs.pkgs` option.
            '';
          };

          _module.check = mkOption {
            type = types.bool;
            internal = true;
            default = true;
            description = "Whether to check whether all option definitions have matching declarations.";
          };

          _module.freeformType = mkOption {
            type = types.nullOr types.optionType;
            internal = true;
            default = null;
            description = ''
              If set, merge all definitions that don't have an associated option
              together using this type. The result then gets combined with the
              values of all declared options to produce the final `
              config` value.

              If this is `null`, definitions without an option
              will throw an error unless {option}`_module.check` is
              turned off.
            '';
          };

          _module.specialArgs = mkOption {
            readOnly = true;
            internal = true;
            description = ''
              Externally provided module arguments that can't be modified from
              within a configuration, but can be used in module imports.
            '';
          };
        };

        config = {
          _module.args = {
            inherit extendModules;
            moduleType = type;
          };
          _module.specialArgs = specialArgs;
        };
      };

      # This function takes an empty attrset as an argument.
      # It could theoretically be replaced with its body,
      # but such a binding is avoided to allow for earlier garbage collection.
      doCollect =
        { }:
        collectModules class (specialArgs.modulesPath or "") (regularModules ++ [ internalModule ]) (
          {
            inherit
              lib
              options
              specialArgs
              ;
            _class = class;
            _prefix = prefix;
            config = addErrorContext "if you get an infinite recursion here, you probably reference `config` in `imports`. If you are trying to achieve a conditional import behavior dependent on `config`, consider importing unconditionally, and using `mkEnableOption` and `mkIf` to control its effect." config;
          }
          // specialArgs
        );

      merged = mergeModules prefix (reverseList (doCollect { }).modules);

      options = merged.matchedOptions;

      config =
        let
          # For definitions that have an associated option
          declaredConfig =
            let
              recurse = mapAttrs (n: v: if v._type or null == "option" then v.value else recurse v);
            in
            recurse options;

          # If freeformType is set, this is for definitions that don't have an associated option
          freeformConfig =
            let
              defs = map (def: {
                file = def.file;
                value = setAttrByPath def.prefix def.value;
              }) merged.unmatchedDefns;
            in
            if defs == [ ] then { } else declaredConfig._module.freeformType.merge prefix defs;

        in
        if declaredConfig._module.freeformType == null then
          declaredConfig
        # Because all definitions that had an associated option ended in
        # declaredConfig, freeformConfig can only contain the non-option
        # paths, meaning recursiveUpdate will never override any value
        else
          recursiveUpdate freeformConfig declaredConfig;

      checkUnmatched =
        if config._module.check && config._module.freeformType == null && merged.unmatchedDefns != [ ] then
          let
            firstDef = head merged.unmatchedDefns;
            baseMsg =
              let
                optText = showOption (prefix ++ firstDef.prefix);
                defText =
                  addErrorContext
                    "while evaluating the error message for definitions for `${optText}', which is an option that does not exist"
                    (addErrorContext "while evaluating a definition from `${firstDef.file}'" (showDefs [ firstDef ]));

                # absInvalidOptionParent is absolute; other variables are relative to the submodule prefix
                absInvalidOptionParent = init (prefix ++ firstDef.prefix);
                invalidOptionParent = init firstDef.prefix;
                siblingOptionNames = attrNames (attrByPath invalidOptionParent { } options);
                candidateNames =
                  if invalidOptionParent == [ ] then remove "_module" siblingOptionNames else siblingOptionNames;
                invalidOptionName = last firstDef.prefix;
                # For small option sets, check all; for large sets, only check distance ≤ 2
                suggestions =
                  if length candidateNames < 100 then
                    pipe candidateNames [
                      (sortOn (levenshtein invalidOptionName))
                      (take 3)
                    ]
                  else
                    pipe candidateNames [
                      # levenshteinAtMost is only fast for distance ≤ 2
                      (filter (levenshteinAtMost 2 invalidOptionName))
                      (sortOn (levenshtein invalidOptionName))
                      (take 3)
                    ];
                suggestion =
                  if suggestions == [ ] then
                    ""
                  else if length suggestions == 1 then
                    "\n\nDid you mean `${showOption (absInvalidOptionParent ++ [ (head suggestions) ])}'?"
                  else
                    "\n\nDid you mean ${
                      concatStringsSep ", " (
                        map (s: "`${showOption (absInvalidOptionParent ++ [ s ])}'") (init suggestions)
                      )
                    } or `${showOption (absInvalidOptionParent ++ [ (last suggestions) ])}'?";
              in
              "The option `${optText}' does not exist. Definition values:${defText}${suggestion}";
          in
          if
            attrNames options == [ "_module" ]
          # No options were declared at all (`_module` is built in)
          # but we do have unmatched definitions, and no freeformType (earlier conditions)
          then
            let
              optionName = showOption prefix;
            in
            if optionName == "" then
              throw ''
                ${baseMsg}

                It seems as if you're trying to declare an option by placing it into `config' rather than `options'!
              ''
            else
              throw ''
                ${baseMsg}

                However there are no options defined in `${showOption prefix}'. Are you sure you've
                declared your options properly? This can happen if you e.g. declared your options in `types.submodule'
                under `config' rather than `options'.
              ''
          else
            throw baseMsg
        else
          null;

      checked = seq checkUnmatched;

      extendModules =
        extendArgs@{
          modules ? [ ],
          specialArgs ? { },
          prefix ? [ ],
        }:
        evalModules (
          evalModulesArgs
          // {
            modules = regularModules ++ modules;
            specialArgs = evalModulesArgs.specialArgs or { } // specialArgs;
            prefix = extendArgs.prefix or evalModulesArgs.prefix or [ ];
          }
        );

      type = types.submoduleWith {
        inherit modules specialArgs class;
      };

      result = withWarnings {
        _type = "configuration";
        options = checked options;
        config = checked (removeAttrs config [ "_module" ]);
        _module = checked (config._module);
        graph = (doCollect { }).graph;
        inherit extendModules type class;
      };
    in
    result;

  # collectModules :: (class: String) -> (modulesPath: String) -> (modules: [ Module ]) -> (args: Attrs) -> ModulesTree
  #
  # Collects all modules recursively through `import` statements, filtering out
  # all modules in disabledModules.
  collectModules =
    class: modulesPath: initialModules: args:
    let
      applyModuleArgs' = applyModuleArgs args;

      # loadModule :: (m: Module) -> (fallbackKey: String) -> (fallbackFile: String) -> LoadedModule
      #
      # Like unifyModuleSyntax, but also imports paths and calls functions if necessary
      # Partially applied where possible, to save on function calls.
      loadModule =
        m:
        if isFunction m then
          fallbackKey: unifyModuleSyntax' (applyModuleArgs' fallbackKey m) fallbackKey
        else if isAttrs m then
          if m._type or "module" == "module" then
            unifyModuleSyntax' m
          else if m._type == "if" || m._type == "override" then
            loadModule { config = m; }
          else
            fallbackKey: fallbackFile:
            throw (
              messages.not_a_module {
                inherit fallbackFile;
                value = m;
                _type = m._type;
                expectedClass = class;
                prefix = args._prefix;
              }
            )
        else if isList m then
          fallbackKey: fallbackFile:
          let
            defs = [
              {
                file = fallbackFile;
                value = m;
              }
            ];
          in
          throw "Module imports can't be nested lists. Perhaps you meant to remove one level of lists? Definitions: ${showDefs defs}"
        else
          _: _:
          let
            contents = import m;
            path = (toString m);
          in
          unifyModuleSyntax' (
            if isFunction contents then applyModuleArgs' path contents else contents
          ) path path;

      throwClassMismatch =
        m:
        throw ''
          The module `${m._file or m.key}` (class: ${lib.strings.escapeNixString m._class}) cannot be imported into a module evaluation that expects class ${lib.strings.escapeNixString class}.

          Help:
          - Ensure that you are importing the correct module.
          - Verify that the module's `_class`, ${lib.strings.escapeNixString m._class} matches the expected `class` ${lib.strings.escapeNixString class}.
          - If you are using a custom class, make sure it is correctly defined and used consistently across your modules.
        '';

      # isDisabled :: String -> [ { disabled, file } ] -> StructuredModule -> bool
      #
      # Figures out whether a `StructuredModule` is disabled.
      isDisabled =
        modulesPath: disabledList:
        let
          moduleKey =
            file: m:
            if isString m then
              if substring 0 1 m == "/" then m else toString modulesPath + "/" + m

            else if isConvertibleWithToString m then
              if m ? key && m.key != toString m then
                throw "Module `${file}` contains a disabledModules item that is an attribute set that can be converted to a string (${toString m}) but also has a `.key` attribute (${m.key}) with a different value. This makes it ambiguous which module should be disabled."
              else
                toString m

            else if m ? key then
              m.key

            else if isAttrs m then
              throw "Module `${file}` contains a disabledModules item that is an attribute set, presumably a module, that does not have a `key` attribute. This means that the module system doesn't have any means to identify the module that should be disabled. Make sure that you've put the correct value in disabledModules: a string path relative to modulesPath, a path value, or an attribute set with a `key` attribute."
            else
              throw "Each disabledModules item must be a path, string, or a attribute set with a key attribute, or a value supported by toString. However, one of the disabledModules items in `${toString file}` is none of that, but is of type ${typeOf m}.";

          disabledKeys = concatMap ({ file, disabled }: map (moduleKey file) disabled) disabledList;
        in
        structuredModule: elem structuredModule.key disabledKeys;

      /**
        Collects all modules recursively into a `[ StructuredModule ]` and a list of disabled modules:

          {
            disabled = [ <list of disabled modules> ];
            # All modules of the main module list
            modules = [
              {
                key = <key1>;
                module = <module for key1>;
                # All modules imported by the module for key1
                modules = [
                  {
                    key = <key1-1>;
                    module = <module for key1-1>;
                    # All modules imported by the module for key1-1
                    modules = [ ... ];
                  }
                  ...
                ];
              }
              ...
            ];
          }
      */
      collectStructuredModules =
        {
          _file,
          key,
          imports,
          ...
        }:
        let
          modules = genList (
            i:
            let
              module = loadModule (elemAt imports i) "${key}:anon-${toString (i + 1)}" _file;
            in
            if class != null && module._class != null && module._class != class then
              throwClassMismatch module
            else if module.imports == [ ] then
              # can't recurse deeper
              {
                key = module.key;
                module = module;
                modules = [ ];
                ${if module.disabledModules != [ ] then "disabled" else null} = [
                  {
                    file = module._file;
                    disabled = module.disabledModules;
                  }
                ];
              }
            else
              let
                collectedImports = collectStructuredModules module;
              in
              {
                key = module.key;
                module = module;
                modules = collectedImports.modules;
                disabled =
                  if module.disabledModules != [ ] then
                    [
                      {
                        file = module._file;
                        disabled = module.disabledModules;
                      }
                    ]
                    ++ collectedImports.disabled
                  else
                    collectedImports.disabled;
              }
          ) (length imports);
        in
        {
          disabled = concatLists (catDisabled modules);
          inherit modules;
        };

      # filterModules :: String -> { disabled, modules } -> [ Module ]
      #
      # Filters a structure as emitted by collectStructuredModules by removing all disabled
      # modules recursively. It returns the final list of unique-by-key modules
      filterModules =
        modulesPath:
        { disabled, modules }:
        let
          isDisabledModule = isDisabled modulesPath disabled;
          keyFilter = filter (attrs: !isDisabledModule attrs);
        in
        catModules (
          genericClosure (
            if disabled == [ ] then
              {
                startSet = modules;
                operator = attrs: attrs.modules;
              }
            else
              {
                startSet = keyFilter modules;
                operator = attrs: keyFilter attrs.modules;
              }
          )
        );

      toGraph =
        modulesPath:
        { disabled, modules }:
        let
          isDisabledModule = isDisabled modulesPath disabled;

          toModuleGraph = structuredModule: {
            disabled = isDisabledModule structuredModule;
            key = structuredModule.key;
            file = structuredModule.module._file;
            imports = map toModuleGraph structuredModule.modules;
          };
        in
        map toModuleGraph (filter (x: x.key != "lib/modules.nix") modules);
    in
    {
      modules = filterModules modulesPath (collectStructuredModules {
        _file = unknownModule;
        key = "";
        imports = initialModules;
      });
      # Intentionally not shared with `modules` above: this allows
      # the return value of `collectStructuredModules`
      # to be garbage collected after `filterModules` returns.
      graph = toGraph modulesPath (collectStructuredModules {
        _file = unknownModule;
        key = "";
        imports = initialModules;
      });
    };

  /**
    Wrap a module with a default location for reporting errors.

    # Inputs

    `file`

    : 1\. Function argument

    `m`

    : 2\. Function argument
  */
  setDefaultModuleLocation = file: m: {
    _file = file;
    imports = [ m ];
  };

  /**
    Massage a module into canonical form, that is, a set consisting
    of ‘options’, ‘config’ and ‘imports’ attributes.

    In the future, this will no longer be accessible outside of Nixpkgs.

    # Inputs

    `file`

    : 1\. Function argument

    `key`

    : 2\. Function argument

    `m`

    : 3\. Function argument
  */
  unifyModuleSyntax =
    file: key: m:
    # Internal representation uses
    unifyModuleSyntax' m key file;

  /**
    Massage a module into canonical form, that is, a set consisting
    of ‘options’, ‘config’ and ‘imports’ attributes.

    This is the same as `unifyModuleSyntax`, just with the order of the
    parameters changed for better partial application.

    # Inputs

    `m`

    : 1\. Function argument

    `key`

    : 2\. Function argument

    `file`

    : 3\. Function argument
  */
  unifyModuleSyntax' =
    let
      attrsToRemove = [
        "_class"
        "_file"
        "key"
        "disabledModules"
        "imports"
        "options"
        "config"
        "meta"
        "freeformType"
      ];
      shorthandAttrsToRemove = [
        "_class"
        "_file"
        "key"
        "disabledModules"
        "require"
        "imports"
        "freeformType"
      ];
    in
    m: key: file:
    let
      addMeta =
        config:
        if m ? meta then
          mkMerge [
            config
            { meta = m.meta; }
          ]
        else
          config;
      addFreeformType =
        config:
        if m ? freeformType then
          mkMerge [
            config
            { _module.freeformType = m.freeformType; }
          ]
        else
          config;
    in
    if m ? config || m ? options then
      if removeAttrs m attrsToRemove != { } then
        let
          badAttrs = removeAttrs m attrsToRemove; # Recompute for the error message
        in
        throw "Module `${key}' has an unsupported attribute `${head (attrNames badAttrs)}'. This is caused by introducing a top-level `config' or `options' attribute. Add configuration attributes immediately on the top level instead, or move all of them (namely: ${toString (attrNames badAttrs)}) into the explicit `config' attribute."
      else
        {
          _file = toString m._file or file;
          _class = m._class or null;
          key = toString m.key or key;
          disabledModules = m.disabledModules or [ ];
          imports = m.imports or [ ];
          options = m.options or { };
          config =
            if m ? meta || m ? freeformType then
              addFreeformType (addMeta (m.config or { }))
            else
              m.config or { };
        }
    else
    # shorthand syntax
    if !isAttrs m then
      throw "module ${file} (${key}) does not look like a module."
    else
      {
        _file = toString m._file or file;
        _class = m._class or null;
        key = toString m.key or key;
        disabledModules = m.disabledModules or [ ];
        imports = m.require or [ ] ++ m.imports or [ ];
        options = { };
        config =
          if m ? freeformType then
            addFreeformType (removeAttrs m shorthandAttrsToRemove)
          else
            removeAttrs m shorthandAttrsToRemove;
      };

  # TODO: remove, now unused
  applyModuleArgsIfFunction =
    key: f: args@{ config, ... }: if isFunction f then applyModuleArgs args key f else f;

  # Module arguments are resolved in a strict manner when attribute set
  # deconstruction is used.  As the arguments are now defined with the
  # config._module.args option, the strictness used on the attribute
  # set argument would cause an infinite loop, if the result of the
  # option is given as argument.
  #
  # To work-around the strictness issue on the deconstruction of the
  # attributes set argument, we create a new attribute set which is
  # constructed to satisfy the expected set of attributes.  Thus calling
  # a module will resolve strictly the attributes used as argument but
  # not their values.  The values are forwarding the result of the
  # evaluation of the option.
  applyModuleArgs =
    args@{ config, ... }:
    key: f:
    f (
      # Note: we append in the opposite order such that we can add an error
      # context on the explicit arguments of "args" too. This update
      # operator is used to make the "args@{ ... }: with args.lib;" notation
      # works.
      args
      // mapAttrs (
        name: _:
        addErrorContext ''while evaluating the module argument `${name}' in "${key}":'' (
          args.${name} or (addErrorContext
            "noting that argument `${name}` is not externally provided, so querying `_module.args` instead, requiring `config`"
            config._module.args.${name}
          )
        )
      ) (functionArgs f)
    );

  # Push down the properties of a definition's value. In the common case
  # of no property to push down, the definition is reused as-is.
  pushDownDefinitions = concatMap (
    { file, value }@def:
    if value ? _type then map (value: { inherit file value; }) (pushDownProperties value) else [ def ]
  );

  /**
    Merge a list of modules.  This will recurse over the option
    declarations in all modules, combining them into a single set.
    At the same time, for each option declaration, it will merge the
    corresponding option definitions in all machines, returning them
    in the ‘value’ attribute of each option.

    This returns a set like
      {
        # A recursive set of options along with their final values
        matchedOptions = {
          foo = { _type = "option"; value = "option value of foo"; ... };
          bar.baz = { _type = "option"; value = "option value of bar.baz"; ... };
          ...
        };
        # A list of definitions that weren't matched by any option
        unmatchedDefns = [
          { file = "file.nix"; prefix = [ "qux" ]; value = "qux"; }
          ...
        ];
      }

    # Inputs

    `prefix`

    : 1\. Function argument

    `modules`

    : 2\. Function argument
  */
  mergeModules =
    prefix: modules:
    mergeModules' prefix modules (
      concatMap (
        { _file, config, ... }:
        # Fast path for the common case of no property to push down.
        if config ? _type then
          map (value: {
            file = _file;
            inherit value;
          }) (pushDownProperties config)
        else
          [
            {
              file = _file;
              value = config;
            }
          ]
      ) modules
    );

  mergeModules' =
    let
      catUnmatched = catAttrs "unmatchedDefns";
      # Convert an option tree decl to a submodule option decl
      optionTreeToOption =
        decl:
        if decl.options._type or null == "option" then
          decl
        else
          decl
          // {
            options = mkOption {
              type = types.submoduleWith {
                modules = [ { options = decl.options; } ];
                # `null` is not intended for use by modules. It is an internal
                # value that means "whatever the user has declared elsewhere".
                # This might become obsolete with https://github.com/NixOS/nixpkgs/issues/162398
                shorthandOnlyDefinesConfig = null;
              };
            };
          };
    in
    prefix: modules: configs:
    let
      # an attrset 'name' => results from all submodules that declare ‘name’.
      resultsByName =
        zipAttrsWith
          (
            name: decls:
            # We're descending into attribute ‘name’.
            # Fast path for the overwhelmingly common case: a single option declaration.
            if length decls == 1 && (head decls).options._type or null == "option" then
              {
                matchedOptions = evalSingleOptionDecl (prefix ++ [ name ]) (head decls) (
                  rawDefinitionsByName.${name} or [ ]
                );
              }
            else
              let
                loc = prefix ++ [ name ];
                isOptionDecl =
                  m:
                  m.options ? _type
                  && (m.options._type == "option" || throwDeclarationTypeError loc m.options._type m._file);
              in
              if all isOptionDecl decls then
                {
                  matchedOptions = evalOptionValue loc (mergeOptionDecls loc decls) (
                    rawDefinitionsByName.${name} or [ ]
                  );
                }
              # This may look like duplicate computations are performed,
              # but testing with a minimal NixOS config (defined below):
              #
              # 1. In 87% of cases, the fast path above applies
              # 2. In 12% of cases, there's only one decl and we short-circuit
              # 3. In another 1% of cases, we loop again and short-circuit when
              #    any isOptionDecl decls` fails
              # 4. In the final case, we pass the `any` and have to refilter.
              #    This only triggers in 2 of the 50000 calls to this function.
              #
              # The minimal config was defined with this expression:
              #
              # let nixos = import ./nixos/lib/eval-config.nix {
              #   modules = [
              #     ./nixos/modules/profiles/minimal.nix
              #     {
              #       fileSystems."/" = {
              #         device = "/dev/sda1";
              #         fsType = "ext4";
              #       };
              #       boot.loader.grub.devices = [ "/dev/sda" ];
              #     }
              #   ];
              # }; in nixos.config.system.build.toplevel
              else if length decls != 1 && any isOptionDecl decls then
                let
                  optionDecls = filter isOptionDecl decls;
                in
                if
                  all (x: x.options.type.name or null == "submodule") optionDecls
                # Raw options can only be merged into submodules. Merging into
                # attrsets might be nice, but ambiguous. Suppose we have
                # attrset as a `attrsOf submodule`. User declares option
                # attrset.foo.bar, this could mean:
                #  a. option `bar` is only available in `attrset.foo`
                #  b. option `foo.bar` is available in all `attrset.*`
                #  c. reject and require "<name>" as a reminder that it behaves like (b).
                #  d. magically combine (a) and (c).
                # All of the above are merely syntax sugar though.
                then
                  {
                    matchedOptions = evalOptionValue loc (mergeOptionDecls loc (map optionTreeToOption decls)) (
                      rawDefinitionsByName.${name} or [ ]
                    );
                  }
                else
                  let
                    nonOptions = filter (m: m.options._type or null != "option") decls;
                  in
                  throw "The option `${showOption loc}' in module `${(head optionDecls)._file}' would be a parent of the following options, but its type `${
                    (head optionDecls).options.type.description or "<no description>"
                  }' does not support nested options.\n${showRawDecls loc nonOptions}"
              else
                let
                  # The definitions of 'name' with properties pushed down one level.
                  nested = mergeModules' loc decls (
                    if rawDefinitionsByName ? ${name} then pushDownDefinitions rawDefinitionsByName.${name} else [ ]
                  );
                in
                {
                  matchedOptions = nested.matchedOptions;
                  # Prefix here rather than in the parent, so that the parent can
                  # concatenate the (mostly empty) lists without a function call per name.
                  unmatchedDefns =
                    if nested.unmatchedDefns == [ ] then
                      [ ]
                    else
                      map (def: def // { prefix = [ name ] ++ def.prefix; }) nested.unmatchedDefns;
                }
          )
          (
            map (
              { _file, options, ... }:
              if !(isAttrs options) then
                throw ''
                  An option declaration for `${concatStringsSep "." prefix}' has type
                  `${typeOf options}' rather than an attribute set.
                  Did you mean to define this outside of `options'?
                ''
              else
                mapAttrs (n: option: {
                  inherit _file;
                  pos = unsafeGetAttrPos n options;
                  options = option;
                }) options
            ) modules
          );

      # extract the definitions for each loc
      rawDefinitionsByName = zipAttrs (
        map (
          { file, value }:
          if isAttrs value then
            mapAttrs (n: v: {
              inherit file;
              value = v;
            }) value
          else
            throw (
              messages.non_attrs_config {
                inherit file prefix;
                config = value;
              }
            )
        ) configs
      );
    in
    {
      matchedOptions = mapAttrs (n: v: v.matchedOptions) resultsByName;

      unmatchedDefns =
        if configs == [ ] then
          # When no config values exist, there can be no unmatched config, so
          # we short circuit and avoid evaluating more _options_ than necessary.
          [ ]
        else
          let
            # Definitions for the current prefix that don't have a matching option
            rawUnmatched = removeAttrs rawDefinitionsByName (attrNames resultsByName);
          in
          if rawUnmatched == { } then
            concatLists (catUnmatched (attrValues resultsByName))
          else
            # Interleave by name, to keep the order stable.
            concatLists (
              attrValues (
                mapAttrs (n: v: v.unmatchedDefns or [ ]) resultsByName
                # Set this so we know when the definition first left unmatched territory
                // mapAttrs (name: map (def: def // { prefix = [ name ]; })) rawUnmatched
              )
            );
    };

  throwDeclarationTypeError =
    loc: actualTag: file:
    let
      name = lib.strings.escapeNixIdentifier (lib.lists.last loc);
      path = showOption loc;
      depth = length loc;

      paragraphs = [
        "In module ${file}: expected an option declaration at option path `${path}` but got an attribute set with type ${actualTag}"
      ]
      ++ optional (actualTag == "option-type") ''
        When declaring an option, you must wrap the type in a `mkOption` call. It should look somewhat like:
            ${comment}
            ${name} = lib.mkOption {
              description = ...;
              type = <the type you wrote for ${name}>;
              ...
            };
      '';

      # Ideally we'd know the exact syntax they used, but short of that,
      # we can only reliably repeat the last. However, we repeat the
      # full path in a non-misleading way here, in case they overlook
      # the start of the message. Examples attract attention.
      comment = optionalString (depth > 1) "\n    # ${showOption loc}";
    in
    throw (concatStringsSep "\n\n" paragraphs);

  /**
    Merge multiple option declarations into a single declaration.  In
    general, there should be only one declaration of each option.
    The exception is the ‘options’ attribute, which specifies
    sub-options.  These can be specified multiple times to allow one
    module to add sub-options to an option declared somewhere else
    (e.g. multiple modules define sub-options for ‘fileSystems’).

    'loc' is the list of attribute names where the option is located.

    'opts' is a list of modules.  Each module has an options attribute which
    correspond to the definition of 'loc' in 'opt.file'.

    The submodules of all declarations are substituted into the merged
    option's type, as by `fixupOptionType`.

    # Inputs

    `loc`

    : 1\. Function argument

    `opts`

    : 2\. Function argument
  */
  mergeOptionDecls =
    loc: decls:
    fixupOptionType loc (
      foldl'
        (
          res:
          {
            options,
            _file,
            pos ? null,
            ...
          }:
          let
            typeSet =
              if res ? type && options ? type then
                let
                  mergedType = res.type.typeMerge options.type.functor;
                in
                if mergedType != null then
                  {
                    type = mergedType;
                  }
                else
                  # Keep in sync with the same error below!
                  throw
                    "The option `${showOption loc}' in `${_file}' is already declared in ${showFiles res.declarations}."
              else
                { };
          in
          if
            (res ? default && options ? default)
            || (res ? example && options ? example)
            || (res ? description && options ? description)
            || (res ? apply && options ? apply)
          then
            # Keep in sync with the same error above!
            throw
              "The option `${showOption loc}' in `${_file}' is already declared in ${showFiles res.declarations}."
          else
            options
            // res
            // {
              declarations = res.declarations ++ [ _file ];
              # In the case of modules that are generated dynamically, we won't
              # have exact declaration lines; fall back to just the file being
              # evaluated.
              declarationPositions =
                res.declarationPositions
                ++ (
                  if pos != null then
                    [ pos ]
                  else
                    [
                      {
                        file = _file;
                        line = null;
                        column = null;
                      }
                    ]
                );
              options =
                if options.type.getSubModules or null != null then
                  map (setDefaultModuleLocation _file) options.type.getSubModules ++ res.options
                else
                  res.options;
            }
            // typeSet
        )
        {
          inherit loc;
          declarations = [ ];
          declarationPositions = [ ];
          options = [ ];
        }
        decls
    );

  # evalOptionValue loc (mergeOptionDecls loc [ decl ]) defs,
  # but with a single attribute set update. Keep in sync with evalOptionValue.
  evalSingleOptionDecl =
    loc:
    {
      _file,
      pos,
      options,
    }:
    defs:
    let
      type =
        if options.type.getSubModules or null != null then
          options.type.substSubModules (map (setDefaultModuleLocation _file) options.type.getSubModules)
        else
          options.type or types.unspecified;
      defs' =
        if options ? default then
          [
            {
              file = _file;
              value = mkOptionDefault options.default;
            }
          ]
          ++ defs
        else
          defs;
      res =
        if options.readOnly or false && length defs' > 1 then
          throwReadOnly loc type defs'
        else
          mergeDefinitions loc type defs';

      opt = options // {
        inherit loc type;
        declarations = [ _file ];
        declarationPositions = [
          (
            if pos != null then
              pos
            else
              {
                file = _file;
                line = null;
                column = null;
              }
          )
        ];
        options = [ ];
        value = addErrorContext "while evaluating the option `${showOption loc}':" (
          if options ? apply then options.apply res.mergedValue else res.mergedValue
        );
        highestPrio = res.defsFinal'.highestPrio;
        definitions = catValues res.defsFinal;
        files = catFiles res.defsFinal;
        definitionsWithLocations = res.defsFinal;
        isDefined = res.isDefined;
        valueMeta = res.checkedAndMerged.valueMeta;
        __toString = _: showOption loc;
      };
    in
    if type.deprecationMessage != null then
      warn "The type `types.${type.name}' of option `${showOption loc}' defined in ${showFiles opt.declarations} is deprecated. ${type.deprecationMessage}" opt
    else
      opt;

  /**
    Merge all the definitions of an option to produce the final
    config value.

    # Inputs

    `loc`

    : 1\. Function argument

    `opt`

    : 2\. Function argument

    `defs`

    : 3\. Function argument
  */
  evalOptionValue =
    loc: opt: defs:
    let
      # Add in the default value for this option, if any.
      defs' =
        if opt ? default then
          [
            {
              file = head opt.declarations;
              value = mkOptionDefault opt.default;
            }
          ]
          ++ defs
        else
          defs;

      # Handle properties, check types, and merge everything together.
      res =
        if opt.readOnly or false && length defs' > 1 then
          throwReadOnly loc opt.type defs'
        else
          mergeDefinitions loc opt.type defs';
    in
    (
      if opt.type.deprecationMessage != null then
        warn "The type `types.${opt.type.name}' of option `${showOption loc}' defined in ${showFiles opt.declarations} is deprecated. ${opt.type.deprecationMessage}" opt
      else
        opt
    )
    // {
      value = addErrorContext "while evaluating the option `${showOption loc}':" (
        # Apply the 'apply' function to the merged value. This allows options to
        # yield a value computed from the definitions
        if opt ? apply then opt.apply res.mergedValue else res.mergedValue
      );
      highestPrio = res.defsFinal'.highestPrio;
      definitions = catValues res.defsFinal;
      files = catFiles res.defsFinal;
      definitionsWithLocations = res.defsFinal;
      isDefined = res.isDefined;
      valueMeta = res.checkedAndMerged.valueMeta;
      # This allows options to be correctly displayed using `${options.path.to.it}`
      __toString = _: showOption loc;
    };

  throwReadOnly =
    loc: type: defs:
    let
      # For a better error message, evaluate all readOnly definitions as
      # if they were the only definition.
      separateDefs = map (
        def:
        def
        // {
          value = (mergeDefinitions loc type [ def ]).mergedValue;
        }
      ) defs;
    in
    throw "The option `${showOption loc}' is read-only, but it's set multiple times. Definition values:${showDefs separateDefs}";

  # Throws an error for a type using an ad-hoc `type // { check }` override.
  throwNoV2MergeCoherence =
    loc: type:
    throw ''
      The option `${showOption loc}' has a type `${type.description}' that uses
      an ad-hoc `type // { check = ...; }' override, which is incompatible with
      the v2 merge mechanism.

      Please use `lib.types.addCheck` instead of `type // { check }' to add
      custom validation. For example:

        lib.types.addCheck baseType (value: /* your check */)

      instead of:

        baseType // { check = value: /* your check */; }

      Alternatively, this message may also occur as false positive when mixing Nixpkgs
      versions, if one Nixpkgs is between 83fed2e6..58696117 (Aug 28 - Oct 28 2025)
    '';

  # Merge definitions of a value of a given type.
  mergeDefinitions = loc: type: defs: rec {
    defsFinal' =
      # Fast path: the overwhelming majority of options have exactly one
      # definition whose value carries no property wrapper
      # (mkIf/mkMerge/mkOverride/mkOrder/definition). In that case the
      # discharge/filter/sort pipeline below is a no-op but still allocates
      # several intermediate lists and closures. Detect it up front and hand the
      # original singleton straight to the type merge.
      if
        length defs == 1
        && addErrorContext "while evaluating definitions from `${(head defs).file}':" (
          !(head defs).value ? _type
        )
      then
        {
          values = defs;
          highestPrio = defaultOverridePriority;
        }
      else
        let
          # Process mkMerge and mkIf properties.
          defsNormalized = concatMap (
            { file, value, ... }@def:
            addErrorContext "while evaluating definitions from `${file}':" (
              if value ? _type then
                map (
                  v:
                  if v._type or null == "definition" then
                    v
                  else
                    {
                      inherit file;
                      value = v;
                    }
                ) (dischargeProperties value)
              else
                [
                  def
                ]
            )
          ) defs;

          # Process mkOverride properties.
          defsFiltered = filterOverrides' defsNormalized;
        in
        {
          values =
            # Sort mkOrder properties.
            if any (def: def.value._type or "" == "order") defsFiltered.values then
              sortProperties defsFiltered.values
            else
              defsFiltered.values;
          highestPrio = defsFiltered.highestPrio;
        };
    defsFinal = defsFinal'.values;

    # Type-check the remaining definitions, and merge them. Or throw if no definitions.
    mergedValue =
      if isDefined then
        if type.merge ? v2 then
          # check and merge share the same closure
          # .headError is either not-present, null, or a string describing the error
          if checkedAndMerged.headError or null != null then
            throw "A definition for option `${showOption loc}' is not of type `${type.description}'. TypeError: ${checkedAndMerged.headError.message}"
          else
            checkedAndMerged.value
        else if all (def: type.check def.value) defsFinal then
          type.merge loc defsFinal
        else
          let
            allInvalid = filter (def: !type.check def.value) defsFinal;
          in
          throw "A definition for option `${showOption loc}' is not of type `${type.description}'. Definition values:${showDefs allInvalid}"
      else if type.emptyValue ? value then
        type.emptyValue.value
      else
        # (nixos-option detects this specific error message and gives it special
        # handling.  If changed here, please change it there too.)
        throw
          "The option `${showOption loc}' was accessed but has no value defined. Try setting the option.";

    checkedAndMerged =
      (
        # This function (which is immediately applied) checks that type.merge
        # returns the proper attrset.
        # Once use of the merge.v2 feature has propagated, consider removing this
        # for an estimated one thousandth performance improvement (NixOS by nr.thunks).
        {
          headError,
          value,
          valueMeta,
        }@args:
        args
      )
        (
          if type.merge ? v2 then
            if type.check.isV2MergeCoherent or false then
              let
                r = type.merge.v2 {
                  inherit loc;
                  defs = defsFinal;
                };
              in
              r
              // {
                valueMeta = r.valueMeta // {
                  _internal = {
                    inherit type;
                  };
                };
              }
            else
              throwNoV2MergeCoherence loc type
          else
            {
              headError = null;
              value = mergedValue;
              valueMeta = { };
            }
        );

    isDefined = defsFinal != [ ];

    optionalValue = if isDefined then { value = mergedValue; } else { };
  };

  /**
    Given a config set, expand mkMerge properties, and push down the
    other properties into the children.  The result is a list of
    config sets that do not have properties at top-level.  For
    example,

      mkMerge [ { boot = set1; } (mkIf cond { boot = set2; services = set3; }) ]

    is transformed into

      [ { boot = set1; } { boot = mkIf cond set2; services = mkIf cond set3; } ].

    This transform is the critical step that allows mkIf conditions
    to refer to the full configuration without creating an infinite
    recursion.

    # Inputs

    `cfg`

    : 1\. Function argument
  */
  pushDownProperties =
    let
      pushDownContent =
        f: content:
        if content ? _type then
          map (
            val:
            if isAttrs val then
              mapAttrs f val
            else
              # This does not actually work, since arriving here means we have e.g.
              # (lib.mkIf cond nonAttrs), while an attrset is expected. However,
              # avoiding the mapAttrs call here gives better errors later.
              val
          ) (pushDownProperties content)
        else if isAttrs content then
          # Equivalent to the above `map`, but prevents extra primops and
          # function calls on the hot path.
          [ (mapAttrs f content) ]
        else
          # See above comment on `lib.mkIf cond nonAttrs`
          [ content ];
    in
    cfg:
    if cfg ? _type then
      if cfg._type == "if" then
        pushDownContent (_: mkIf cfg.condition) cfg.content
      else if cfg._type == "merge" then
        concatMap pushDownProperties cfg.contents
      else if cfg._type == "override" then
        pushDownContent (_: mkOverride cfg.priority) cfg.content
      # FIXME: handle mkOrder?
      else
        [ cfg ]
    else
      [ cfg ];

  /**
    Given a config value, expand mkMerge properties, and discharge
    any mkIf conditions.  That is, this is the place where mkIf
    conditions are actually evaluated.  The result is a list of
    config values.  For example, ‘mkIf false x’ yields ‘[]’,
    ‘mkIf true x’ yields ‘[x]’, and

      mkMerge [ 1 (mkIf true 2) (mkIf true (mkIf false 3)) ]

    yields ‘[ 1 2 ]’.

    # Inputs

    `def`

    : 1\. Function argument
  */
  dischargeProperties =
    def:
    if def ? _type then
      if def._type == "if" then
        if def.condition == true then
          dischargeProperties def.content
        else if def.condition == false then
          [ ]
        else
          throw "‘mkIf’ called with a non-Boolean condition"
      else if def._type == "merge" then
        concatMap dischargeProperties def.contents
      else
        [ def ]
    else
      [ def ];

  /**
    Given a list of config values, process the mkOverride properties,
    that is, return the values that have the highest (that is,
    numerically lowest) priority, and strip the mkOverride
    properties.  For example,

      [ { file = "/1"; value = mkOverride 10 "a"; }
        { file = "/2"; value = mkOverride 20 "b"; }
        { file = "/3"; value = "z"; }
        { file = "/4"; value = mkOverride 10 "d"; }
      ]

    yields

      [ { file = "/1"; value = "a"; }
        { file = "/4"; value = "d"; }
      ]

    Note that "z" has the default priority 100.

    # Inputs

    `defs`

    : 1\. Function argument
  */
  filterOverrides = defs: (filterOverrides' defs).values;

  filterOverrides' =
    let
      getPrio =
        def: if def.value._type or "" == "override" then def.value.priority else defaultOverridePriority;
      strip =
        def: if def.value._type or "" == "override" then def // { value = def.value.content; } else def;
    in
    defs:
    # Optimize for the singleton case, equivalent to the `else` clause.
    if length defs == 1 then
      {
        values = map strip defs;
        highestPrio = getPrio (head defs);
      }
    else
      let
        highestPrio = foldl' (prio: def: min (getPrio def) prio) 9999 defs;
      in
      {
        values = concatMap (def: if getPrio def == highestPrio then [ (strip def) ] else [ ]) defs;
        inherit highestPrio;
      };

  /**
    Sort a list of properties.  The sort priority of a property is
    defaultOrderPriority by default, but can be overridden by wrapping the property
    using mkOrder.

    # Inputs

    `defs`

    : 1\. Function argument
  */
  sortProperties =
    defs:
    let
      strip =
        def:
        if def.value._type or "" == "order" then
          def
          // {
            value = def.value.content;
            priority = def.value.priority;
          }
        else
          def;
      defs' = map strip defs;
      compare = a: b: (a.priority or defaultOrderPriority) < (b.priority or defaultOrderPriority);
    in
    sort compare defs';

  # This calls substSubModules, whose entire purpose is only to ensure that
  # option declarations in submodules have accurate position information.
  # mergeOptionDecls already applies it.
  fixupOptionType =
    loc: opt:
    # With no submodules left to substitute, there's nothing to fix up.
    # This makes fixupOptionType idempotent.
    if opt.type.getSubModules or null == null || opt.options or [ ] == [ ] then
      if opt ? type then opt else opt // { type = types.unspecified; }
    else
      opt
      // {
        type = opt.type.substSubModules opt.options;
        options = [ ];
      };

  /**
    Merge an option's definitions in a way that preserves the priority of the
    individual attributes in the option value.

    This does not account for all option semantics, such as readOnly.

    # Inputs

    `opt`

    : 1\. Function argument

    # Type

    ```
    mergeAttrDefinitionsWithPrio :: Option -> { [String] :: { highestPrio :: Int; value :: Any; } }
    ```
  */
  mergeAttrDefinitionsWithPrio =
    opt:
    let
      defsByAttr = concatLists (
        concatMap (
          { value, ... }@def:
          map (mapAttrsToList (
            k: value: {
              ${k} = def // {
                inherit value;
              };
            }
          )) (pushDownProperties value)
        ) opt.definitionsWithLocations
      );
    in
    assert opt.type.name == "attrsOf" || opt.type.name == "lazyAttrsOf";
    zipAttrsWith (
      k: v:
      let
        merging = mergeDefinitions (opt.loc ++ [ k ]) opt.type.nestedTypes.elemType v;
      in
      {
        value = merging.mergedValue;
        highestPrio = merging.defsFinal'.highestPrio;
      }
    ) defsByAttr;

  /**
    Make a definition that applies only when `condition` is `true`.

    The module system reads `condition` only after it collects all definitions.
    Thus `condition` can use `config`, and a plain `if` cannot.
    Refer to [Delaying Conditionals](https://nixos.org/manual/nixos/unstable/#sec-option-definitions-delaying-conditionals).

    Use `mkIf` as `config`, on one attribute, or as the value of one option.
    You can also use it as an item in `imports`.
    If `condition` is `false`, the module system removes the definition and does not evaluate `content`.
    The option keeps its other definitions, or its default.

    `mkIf` has no `else`.
    Use two `mkIf` items in [`mkMerge`](#function-library-lib.modules.mkMerge):

    ```nix
    mkMerge [ (mkIf cond a) (mkIf (!cond) b) ]
    ```

    Put `mkOverride` and `mkOrder` in `mkIf`, not around it: `mkIf cond (mkForce x)`.

    # Inputs

    `condition`

    : A Boolean. Any other value causes an error.

    `content`

    : The definition that applies when `condition` is `true`.

    # Type

    ```
    mkIf :: Bool -> a -> AttrSet
    ```

    # Examples
    :::{.example}
    ## `lib.modules.mkIf` usage example

    ```nix
    { config, lib, ... }:
    {
      networking.firewall.allowedTCPPorts = lib.mkIf config.services.nginx.enable [ 80 443 ];
    }
    ```

    :::
  */
  mkIf = condition: content: {
    _type = "if";
    inherit condition content;
  };

  mkAssert =
    assertion: message: content:
    mkIf (if assertion then true else throw "\nFailed assertion: ${message}") content;

  /**
    Put a list of option definitions into one value.

    Use `mkMerge` at any level of the configuration:

    - As `config`. Each item is an attribute set of option definitions.
    - On one attribute, such as `networking.firewall`. Each item sets options below that attribute.
    - As the value of one option. Each item is one definition of that option.

    Do not use `mkMerge` in `imports`. It is not a module.
    Refer to [Merging Configurations](https://nixos.org/manual/nixos/unstable/#sec-option-definitions-merging).

    # How the items merge

    `mkMerge` does not merge the items.
    The module system moves each item down to the options that the item sets.
    It also moves a `mkIf` or `mkOverride` on an item down to each of these options.
    Each result is one definition of its option:

    ```nix
    a = mkMerge [
      { x = [ 1 ]; }
      (mkIf cond { x = [ 2 ]; y = true; })
    ];
    # The module system reads this as three definitions:
    #   a.x = [ 1 ];
    #   a.x = mkIf cond [ 2 ];
    #   a.y = mkIf cond true;
    ```

    These definitions join the definitions from all other modules.
    Then the [option type](https://nixos.org/manual/nixos/unstable/#sec-option-types) merges all definitions of an option in one step.
    Thus the items get no [priority](https://nixos.org/manual/nixos/unstable/#sec-option-definitions-setting-priorities) over other modules.
    For example, `a.x = mkForce [ 3 ];` in another module removes both definitions of `a.x`.

    # Common errors

    Put `mkOverride` and `mkOrder` in `mkMerge`, not around it:

    ```nix
    # Correct:
    mkMerge [ (mkForce [ 1 ]) (mkForce [ 2 ]) ]
    # Type error. The option gets the mkMerge attribute set as its value:
    mkForce (mkMerge [ [ 1 ] [ 2 ] ])
    ```

    Do not make the list from options below the attribute that `mkMerge` sets.
    For `config`, this is all options.
    Put each condition in a `mkIf` item.
    Refer to [Delaying Conditionals](https://nixos.org/manual/nixos/unstable/#sec-option-definitions-delaying-conditionals).

    ```nix
    # Infinite recursion:
    services.foo = mkMerge (optional config.services.foo.enable { port = 80; });
    # Correct:
    services.foo = mkMerge [ (mkIf config.services.foo.enable { port = 80; }) ];
    ```

    Do not use `//` on the result of `mkMerge`.
    The module system ignores the added attributes and shows no error.
    Add the attributes to the list instead.

    # Inputs

    `contents`

    : List of definitions. An item can itself be a `mkMerge`, `mkIf`, `mkOverride` or `mkOrder`.

    # Type

    ```
    mkMerge :: [ a ] -> AttrSet
    ```

    # Examples
    :::{.example}
    ## `lib.modules.mkMerge` usage example

    ```nix
    { config, lib, pkgs, ... }:
    {
      config = lib.mkMerge [
        { environment.systemPackages = [ pkgs.git ]; }
        (lib.mkIf config.services.nginx.enable {
          networking.firewall.allowedTCPPorts = [ 80 443 ];
        })
      ];
    }
    ```

    :::

    :::{.example}
    ## `lib.modules.mkMerge` on one attribute

    ```nix
    { config, lib, ... }:
    {
      networking.firewall = lib.mkMerge [
        { allowedTCPPorts = [ 22 ]; }
        (lib.mkIf config.services.nginx.enable {
          allowedTCPPorts = [ 80 443 ];
          allowedUDPPorts = [ 443 ];
        })
      ];
    }
    ```

    :::
  */
  mkMerge = contents: {
    _type = "merge";
    inherit contents;
  };

  /**
    Returns a definition with file location information.
  */
  mkDefinition = args@{ file, value, ... }: args // { _type = "definition"; };

  /**
    Labels a definition with a priority.
    See the documentation of `filterOverrides` for the interpretation of the priority value.
    Nesting this function usually leads to an invalid definition.
    `mkDefault`, `mkOptionDefault`, and `mkForce` partially apply `mkOverride` with common priorities used in the NixOS module system.

    # Inputs

    `priority`

    : A numeric value representing the precedence.
      See the documentation of `filterOverrides` for the interpretation of this value.

    `content`

    : The definition to be labeled with a given priority.

    # Examples
    :::{.example}
    ## `lib.modules.mkOverride` usage example

    ```nix
    mkOverride 1000 "hello, world!"
    => { _type = "override"; content = "hello, world!"; priority = 1000; }
    ```

    ```nix
    (lib.evalModules {
      modules = [
        { options.foo = lib.mkOption { }; }
        { config.foo = lib.mkOverride 20 1; }
        { config.foo = lib.mkOverride 10 2; }
      ];
    }).config
    => { foo = 2; }
    ```
    :::
  */
  mkOverride = priority: content: {
    _type = "override";
    inherit priority content;
  };

  /**
    Labels a definition with the priority of option declaration defaults.
  */
  mkOptionDefault = mkOverride 1500;

  /**
    Labels a definition with the priority used in config sections of non-user modules to set a default.
  */
  mkDefault = mkOverride 1000;

  /**
    The override priority of a definition without `mkOverride`: 100.
  */
  defaultOverridePriority = 100;

  /**
    Labels a definition with the priority used in image media profiles.
    Image media profiles can be derived by inclusion into host config, hence needing to override host config, but do allow users to `mkForce`.
  */
  mkImageMediaOverride = mkOverride 60;

  /**
    Labels a definition with a high priority (low value).
  */
  mkForce = mkOverride 50;

  /**
    Labels a definition with used by {command}`nixos-rebuild build-vm`.
  */
  mkVMOverride = mkOverride 10;

  mkFixStrictness = warn "lib.mkFixStrictness has no effect and will be removed. It returns its argument unmodified, so you can just remove any calls." id;

  /**
    Give a definition an order priority.
    The module system sorts the definitions of an option by this number, lowest first, before the option type merges them.
    Definitions with the same number keep their order.
    A definition without `mkOrder` has priority [`defaultOrderPriority`](#function-library-lib.modules.defaultOrderPriority) (1000).
    Refer to [Ordering Definitions](https://nixos.org/manual/nixos/unstable/#sec-option-definitions-ordering).

    `mkOrder` removes no definitions.
    It changes the result only for a type that depends on order, such as `types.listOf` or `types.lines`.

    Use `mkOrder` only on the value of one option.
    The module system does not move it down from an attribute set: `config = mkAfter { ... }` fails.
    Put `mkOrder` in `mkOverride`, `mkMerge` and `mkIf`: `mkIf cond (mkForce (mkBefore x))`.

    # Inputs

    `priority`

    : An integer. Common values have their own functions: [`mkBefore`](#function-library-lib.modules.mkBefore) (500) and [`mkAfter`](#function-library-lib.modules.mkAfter) (1500).

    `content`

    : The definition.

    # Type

    ```
    mkOrder :: Int -> a -> AttrSet
    ```

    # Examples
    :::{.example}
    ## `lib.modules.mkOrder` usage example

    ```nix
    { lib, pkgs, ... }:
    {
      # The module system puts this list before the definitions from other modules.
      environment.systemPackages = lib.mkBefore [ pkgs.git ];
    }
    ```

    :::
  */
  mkOrder = priority: content: {
    _type = "order";
    inherit priority content;
  };

  /**
    Applies a function to the value inside a definition,
    preserving all surrounding properties (`mkForce`, `mkOrder`, `mkIf`, etc.).
  */
  mapDefinitionValue =
    f: def:
    if def ? _type then
      if def._type == "merge" then
        def // { contents = map (mapDefinitionValue f) def.contents; }
      else if def._type == "if" then
        def // { content = mapDefinitionValue f def.content; }
      else if def._type == "override" then
        def // { content = mapDefinitionValue f def.content; }
      else if def._type == "order" then
        def // { content = mapDefinitionValue f def.content; }
      else if def._type == "definition" then
        def // { value = mapDefinitionValue f def.value; }
      else
        f def
    else
      f def;

  /**
    Consume the `options` metadata of the submodules typed by `attrsOf submodule`.

    It also works with `lazyAttrsOf` and `attrsWith`.

    # Inputs

    1. A function that takes `name: { cfg, opt }:` and returns anything.
       `name` is the attribute name at the level of `attrsOf`.
       `cfg` is the corresponding option *value*, as typically found in `config`.
       `opt` is the corresponding evaluated option, as typically found in `options`.

    2. An `options` attribute value, e.g. `options.users.groups`.

    # Output

    An attribute set whose attribute names correspond to the definitions of the
    option, and whose values are the return value of the passed function.

    # Type

    ```
    mapAttrsOfSubmodule :: (String -> { cfg :: AttrSet, opt :: AttrSet } -> a) -> Option -> AttrSetOf a
    ```

    `Option` refers to an evaluated option,
    retrievable from the `options` module argument
    or the `options` configuration attribute returned by `evalModules`.
    It carries attribute `_type = "option";`.

    # Example

    :::{.example}
    ## Use `mapAttrsOfSubmodule` to distinguish which NixOS system services are explicitly enabled or disabled
    ```nix
    lib.modules.mapAttrsOfSubmodule
      (name: { cfg, opt }:
        {
          isExplicit = opt.enable.highestPrio < (lib.mkOptionDefault null).priority;
          value = cfg.enable;
        })
      (pkgs.nixos { }).options.systemd.services
    =>
    {
      console-getty = {
        isExplicit = true;
        value = false;
      };
      "container-getty@" = {
        isExplicit = false;
        value = true;
      };
      # ...
    }
    ```

    :::
  */
  mapAttrsOfSubmodule =
    f: opt:
    assert opt._type or null == "option";
    assert opt.type.name == "attrsOf" || opt.type.name == "lazyAttrsOf";
    assert opt.type.nestedTypes.elemType.name == "submodule";

    mapAttrs (
      name: attrMeta:
      f name {
        cfg = attrMeta.configuration.config;
        opt = attrMeta.configuration.options;
      }
    ) opt.valueMeta.attrs;

  /**
    `mkOrder 500`. The definition comes before definitions without `mkOrder`.
  */
  mkBefore = mkOrder 500;

  /**
    The order priority of a definition without `mkOrder`: 1000.
  */
  defaultOrderPriority = 1000;

  /**
    `mkOrder 1500`. The definition comes after definitions without `mkOrder`.
  */
  mkAfter = mkOrder 1500;

  # Convenient property used to transfer all definitions and their
  # properties from one option to another. This property is useful for
  # renaming options, and also for including properties from another module
  # system, including sub-modules.
  #
  #   { config, options, ... }:
  #
  #   {
  #     # 'bar' might not always be defined in the current module-set.
  #     config.foo.enable = mkAliasDefinitions (options.bar.enable or {});
  #
  #     # 'barbaz' has to be defined in the current module-set.
  #     config.foobar.paths = mkAliasDefinitions options.barbaz.paths;
  #   }
  #
  # Note, this is different than taking the value of the option and using it
  # as a definition, as the new definition will not keep the mkOverride /
  # mkDefault properties of the previous option.
  #
  mkAliasDefinitions = mkAliasAndWrapDefinitions id;
  mkAliasAndWrapDefinitions = wrap: option: mkIf option.isDefined (wrap (mkMerge option.definitions));

  # Similar to mkAliasAndWrapDefinitions but copies over the priority from the
  # option as well.
  #
  # If a priority is not set, it assumes a priority of defaultOverridePriority.
  mkAliasAndWrapDefsWithPriority =
    wrap: option:
    let
      prio = option.highestPrio or defaultOverridePriority;
      defsWithPrio = map (mkOverride prio) option.definitions;
    in
    mkIf option.isDefined (wrap (mkMerge defsWithPrio));

  mkAliasIfDef =
    lib.warn "Usage of 'mkAliasIfDef' has been deprecated. Use 'mkIf option.isDefined' instead."
      (option: mkIf option.isDefined);

  /**
    Evaluate `modules` with [`evalModules`](#module-system-lib-evalModules), with `args` as module arguments and `check = false`.

    Do not use it in new code.
    It passes the `args` and `check` arguments of `evalModules`, and both cause a deprecation warning.
    Use `evalModules`, and set `_module.args` and `_module.check` in a module instead.

    # Inputs

    `modules`

    : A list of modules.

    `args`

    : An attribute set of module arguments.
  */
  fixMergeModules =
    modules: args:
    evalModules {
      inherit modules args;
      check = false;
    };

  /**
    Returns a module that causes a warning to be shown if the
    specified option is defined. For example,

      mkRemovedOptionModule [ "boot" "loader" "grub" "bootDevice" ] "<replacement instructions>"

    causes a assertion if the user defines boot.loader.grub.bootDevice.

    replacementInstructions is a string that provides instructions on
    how to achieve the same functionality without the removed option,
    or alternatively a reasoning why the functionality is not needed.
    replacementInstructions SHOULD be provided!

    # Inputs

    `optionName`

    : 1\. Function argument

    `replacementInstructions`

    : 2\. Function argument
  */
  mkRemovedOptionModule =
    optionName: replacementInstructions:
    { options, ... }:
    {
      options = setAttrByPath optionName (mkOption {
        visible = false;
        apply =
          x:
          throw "The option `${showOption optionName}' can no longer be used since it's been removed. ${replacementInstructions}";
      });
      config.assertions =
        let
          opt = getAttrFromPath optionName options;
        in
        [
          {
            assertion = !opt.isDefined;
            message = ''
              The option definition `${showOption optionName}' in ${showFiles opt.files} no longer has any effect; please remove it.
              ${replacementInstructions}
            '';
          }
        ];
    };

  /**
    Returns a module that causes a warning to be shown if the
    specified "from" option is defined; the defined value is however
    forwarded to the "to" option. This can be used to rename options
    while providing backward compatibility. For example,

      mkRenamedOptionModule [ "boot" "copyKernels" ] [ "boot" "loader" "grub" "copyKernels" ]

    forwards any definitions of boot.copyKernels to
    boot.loader.grub.copyKernels while printing a warning.

    This also copies over the priority from the aliased option to the
    non-aliased option.

    # Inputs

    `from`

    : The "from" option path as list of strings.
      Option must not exist in the current module set.

    `to`

    : The "to" option path as list of strings.
      Option must already exist in the current module set.

    # Limitations

    - The "to" option must already be declared.
    - The "from" option should not be declared, as this function will declare it.
    - "to" Options whose types don't support merging at any level of their structure (like `types.raw`,
      or `types.attrsOf types.raw` where the attribute values can't merge) are not well-supported
      because this function wraps aliased definitions in `mkMerge`.
  */
  mkRenamedOptionModule =
    from: to:
    doRename {
      inherit from to;
      visible = false;
      warn = true;
      use = trace "Obsolete option `${showOption from}' is used. It was renamed to `${showOption to}'.";
    };

  mkRenamedOptionModuleWith =
    {
      /**
        Old option path as list of strings.
      */
      from,
      /**
        New option path as list of strings.
      */
      to,
      /**
        Release number of the first release that contains the rename, ignoring backports.
        Set it to the upcoming release, matching the nixpkgs/.version file.
      */
      sinceRelease,
    }:
    doRename {
      inherit from to;
      visible = false;
      warn = oldestSupportedReleaseIsAtLeast sinceRelease;
      use = warnIf (oldestSupportedReleaseIsAtLeast sinceRelease) "Obsolete option `${showOption from}' is used. It was renamed to `${showOption to}'.";
    };

  /**
    Returns a module that causes a warning to be shown if any of the "from"
    option is defined; the defined values can be used in the "mergeFn" to set
    the "to" value.
    This function can be used to merge multiple options into one that has a
    different type.

    "mergeFn" takes the module "config" as a parameter and must return a value
    of "to" option type.

      mkMergedOptionModule
        [ [ "a" "b" "c" ]
          [ "d" "e" "f" ] ]
        [ "x" "y" "z" ]
        (config:
          let value = p: getAttrFromPath p config;
          in
          if      (value [ "a" "b" "c" ]) == true then "foo"
          else if (value [ "d" "e" "f" ]) == true then "bar"
          else "baz")

    - options.a.b.c is a removed boolean option
    - options.d.e.f is a removed boolean option
    - options.x.y.z is a new str option that combines a.b.c and d.e.f
      functionality

    This show a warning if any a.b.c or d.e.f is set, and set the value of
    x.y.z to the result of the merge function

    # Inputs

    `from`

    : 1\. Function argument

    `to`

    : 2\. Function argument

    `mergeFn`

    : 3\. Function argument
  */
  mkMergedOptionModule =
    from: to: mergeFn:
    { config, options, ... }:
    {
      options = foldl' recursiveUpdate { } (
        map (
          path:
          setAttrByPath path (mkOption {
            visible = false;
            # To use the value in mergeFn without triggering errors
            default = "_mkMergedOptionModule";
          })
        ) from
      );

      config = {
        warnings = filter (x: x != "") (
          map (
            f:
            let
              val = getAttrFromPath f config;
              opt = getAttrFromPath f options;
            in
            optionalString (val != "_mkMergedOptionModule")
              "The option `${showOption f}' defined in ${showFiles opt.files} has been changed to `${showOption to}' that has a different type. Please read `${showOption to}' documentation and update your configuration accordingly."
          ) from
        );
      }
      // setAttrByPath to (
        mkMerge (
          optional (any (f: (getAttrFromPath f config) != "_mkMergedOptionModule") from) (mergeFn config)
        )
      );
    };

  /**
    Single "from" version of mkMergedOptionModule.
    Returns a module that causes a warning to be shown if the "from" option is
    defined; the defined value can be used in the "mergeFn" to set the "to"
    value.
    This function can be used to change an option into another that has a
    different type.

    "mergeFn" takes the module "config" as a parameter and must return a value of
    "to" option type.

      mkChangedOptionModule [ "a" "b" "c" ] [ "x" "y" "z" ]
        (config:
          let value = getAttrFromPath [ "a" "b" "c" ] config;
          in
          if   value > 100 then "high"
          else "normal")

    - options.a.b.c is a removed int option
    - options.x.y.z is a new str option that supersedes a.b.c

    This show a warning if a.b.c is set, and set the value of x.y.z to the
    result of the change function

    # Inputs

    `from`

    : 1\. Function argument

    `to`

    : 2\. Function argument

    `changeFn`

    : 3\. Function argument
  */
  mkChangedOptionModule =
    from: to: changeFn:
    mkMergedOptionModule [ from ] to changeFn;

  /**
    Like ‘mkRenamedOptionModule’, but doesn't show a warning.

    # Inputs

    `from`

    : 1\. Function argument

    `to`

    : 2\. Function argument
  */
  mkAliasOptionModule =
    from: to:
    doRename {
      inherit from to;
      visible = true;
      warn = false;
      use = id;
    };

  /**
    Deprecated alias of mkAliasOptionModule that uses MD docs.
    This function is no longer necessary will be removed in 26.05`.
  */
  mkAliasOptionModuleMD = lib.warn "mkAliasOptionModuleMD is deprecated and will be removed in 26.05; please use mkAliasOptionModule." mkAliasOptionModule;

  /**
    mkDerivedConfig : Option a -> (a -> Definition b) -> Definition b

    Create config definitions with the same priority as the definition of another option.
    This should be used for option definitions where one option sets the value of another as a convenience.
    For instance a config file could be set with a `text` or `source` option, where text translates to a `source`
    value using `mkDerivedConfig options.text (pkgs.writeText "filename.conf")`.

    It takes care of setting the right priority using `mkOverride`.

    # Inputs

    `opt`

    : 1\. Function argument

    `f`

    : 2\. Function argument
  */
  # TODO: make the module system error message include information about `opt` in
  # error messages about conflicts. E.g. introduce a variation of `mkOverride` which
  # adds extra location context to the definition object. This will allow context to be added
  # to all messages that report option locations "this value was derived from <full option name>
  # which was defined in <locations>". It can provide a trace of options that contributed
  # to definitions.
  mkDerivedConfig = opt: f: mkOverride (opt.highestPrio or defaultOverridePriority) (f opt.value);

  /**
    Returns a module that help declares an option that has been renamed.
    When a value is defined for the old option, it is forwarded to the `to` option.
  */
  doRename =
    {
      # List of strings representing the attribute path of the old option.
      from,
      # List of strings representing the attribute path of the new option.
      to,
      # Boolean, whether the old option is to be included in documentation.
      visible,
      # Whether to warn when a value is defined for the old option.
      # NOTE: This requires the NixOS assertions module to be imported, so
      #        - this generally does not work in submodules
      #        - this may or may not work outside NixOS
      warn,
      # A function that is applied to the option value, to form the value
      # of the old `from` option.
      #
      # For example, the identity function can be passed, to return the option value unchanged.
      # ```nix
      # use = x: x;
      # ```
      #
      # To add a warning, you can pass the partially applied `warn` function.
      # ```nix
      # use = lib.warn "Obsolete option `${opt.old}' is used. Use `${opt.to}' instead.";
      # ```
      use,
      # Legacy option, enabled by default: whether to preserve the priority of definitions in `old`.
      withPriority ? true,
      # A boolean that defines the `mkIf` condition for `to`.
      # If the condition evaluates to `true`, and the `to` path points into an
      # `attrsOf (submodule ...)`, then `doRename` would cause an empty module to
      # be created, even if the `from` option is undefined.
      # By setting this to an expression that may return `false`, you can inhibit
      # this undesired behavior.
      #
      # Example:
      #
      # ```nix
      # { config, lib, ... }:
      # let
      #   inherit (lib) mkOption mkEnableOption types doRename;
      # in
      # {
      #   options = {
      #
      #     # Old service
      #     services.foo.enable = mkEnableOption "foo";
      #
      #     # New multi-instance service
      #     services.foos = mkOption {
      #       type = types.attrsOf (types.submodule …);
      #     };
      #   };
      #   imports = [
      #     (doRename {
      #       from = [ "services" "foo" "bar" ];
      #       to = [ "services" "foos" "" "bar" ];
      #       visible = true;
      #       warn = false;
      #       use = x: x;
      #       withPriority = true;
      #       # Only define services.foos."" if needed. (It's not just about `bar`)
      #       condition = config.services.foo.enable;
      #     })
      #   ];
      # }
      # ```
      condition ? true,
    }:
    { config, options, ... }:
    let
      fromOpt = getAttrFromPath from options;
      toOf = attrByPath to (abort "Renaming error: option `${showOption to}' does not exist.");
      toType =
        let
          opt = attrByPath to { } options;
        in
        opt.type or (types.submodule { });
    in
    {
      options = setAttrByPath from (
        mkOption {
          inherit visible;
          description = "Alias of {option}`${showOption to}`.";
          apply = x: use (toOf config);
        }
        // optionalAttrs (toType != null) {
          type = toType;
        }
      );
      config = mkIf condition (mkMerge [
        (optionalAttrs (options ? warnings) {
          warnings =
            optional (warn && fromOpt.isDefined)
              "The option `${showOption from}' defined in ${showFiles fromOpt.files} has been renamed to `${showOption to}'.";
        })
        (
          if withPriority then
            mkAliasAndWrapDefsWithPriority (setAttrByPath to) fromOpt
          else
            mkAliasAndWrapDefinitions (setAttrByPath to) fromOpt
        )
      ]);
    };

  /**
    `importApply file arg :: Path -> a -> Module`,  where `import file :: a -> Module`

    `importApply` imports a Nix expression file much like the module system would,
    after passing an extra positional argument to the function in the file.

    This function should be used when declaring a module in a file that refers to
    values from a different scope, such as that in a flake.

    It solves the problems of alternative solutions:

    - While `importApply file arg` is _mostly_ equivalent to
      `import file arg`, the latter returns a module without a location,
      as `import` only returns the contained expression. This leads to worse
      error messages.

    - Using `specialArgs` to provide arguments to all modules. This effectively
      creates an incomplete module, and requires the user of the module to
      manually pass the `specialArgs` to the configuration, which is error-prone,
      verbose, and unnecessary.

    The nix file must contain a function that returns a module.
    A module may itself be a function, so the file is often a function with two
    positional arguments instead of one. See the example below.

    This function does not add support for deduplication and `disabledModules`,
    although that could be achieved by wrapping the returned module and setting
    the `key` module attribute.
    The reason for this omission is that the file path is not guaranteed to be
    a unique identifier for the module, as two instances of the module may
    reference different `arg`s in their closures.

    Example

        # lib.nix
        imports = [
          (lib.modules.importApply ./module.nix { bar = bar; })
        ];

        # module.nix
        { bar }:
        { lib, config, ... }:
        {
          options = ...;
          config = ... bar ...;
        }
  */
  importApply =
    modulePath: staticArg: lib.setDefaultModuleLocation modulePath (import modulePath staticArg);

  /**
    Use this function to import a JSON file as NixOS configuration.

    modules.importJSON :: path -> attrs

    # Inputs

    `file`

    : 1\. Function argument
  */
  importJSON = file: {
    _file = file;
    config = lib.importJSON file;
  };

  /**
    Use this function to import a TOML file as NixOS configuration.

    modules.importTOML :: path -> attrs

    # Inputs

    `file`

    : 1\. Function argument
  */
  importTOML = file: {
    _file = file;
    config = lib.importTOML file;
  };

  private =
    mapAttrs
      (
        k:
        warn "External use of `lib.modules.${k}` is deprecated. If your use case isn't covered by non-deprecated functions, we'd like to know more and perhaps support your use case well, instead of providing access to these low level functions. In this case please open an issue in https://github.com/nixos/nixpkgs/issues/."
      )
      {
        inherit
          applyModuleArgsIfFunction
          dischargeProperties
          mergeModules
          mergeModules'
          pushDownProperties
          unifyModuleSyntax
          ;
        collectModules = collectModules null;
      };

  /**
    Error messages produced by the module system.

    We factor these out to improve the flow when reading the code.

    Functions in `messages` that produce error messages are spelled in
    lower_snake_case. This goes against the convention in order to make the
    error message implementation more readable, and to visually distinguish
    them from other functions in the module system.
  */
  messages =
    let
      inherit (lib.strings) concatMapStringsSep escapeNixString trim;
      /**
        "" or ", in file FOO"
      */
      into_fallback_file_maybe =
        file:
        optionalString (
          file != null && file != unknownModule
        ) ", while trying to load a module into ${toString file}";

      into_prefix_maybe =
        prefix:
        optionalString (prefix != [ ]) ", while trying to load a module into ${code (showOption prefix)}";

      /**
        Format text with one line break between each list item.
      */
      lines = concatMapStringsSep "\n" trim;

      /**
        Format text with two line break between each list item.
      */
      paragraphs = concatMapStringsSep "\n\n" trim;

      /**
        ```
        optionalMatch
          { foo = "Foo result";
            bar = "Bar result";
          } "foo"
          ==  [ "Foo result" ]

        optionalMatch { foo = "Foo"; } "baz"  ==  [ ]

        optionalMatch { foo = "Foo"; } true   ==  [ ]
        ```
      */
      optionalMatch =
        cases: value: if isString value && cases ? ${value} then [ cases.${value} ] else [ ];

      # esc = builtins.fromJSON "\"\\u001b\"";
      esc = builtins.fromJSON "\"\\u001b\"";
      # Bold purple for warnings
      warn = s: "${esc}[1;35m${s}${esc}[0m";
      # Bold green for suggestions
      good = s: "${esc}[1;32m${s}${esc}[0m";
      # Bold, default color for code
      code = s: "${esc}[1m${s}${esc}[0m";

    in
    {
      # TODO: I have my doubts that this error would occur when option definitions are not matched.
      #       The implementation of this check used to be tied to a superficially similar check for
      #       options, so maybe that's why this is here.
      non_attrs_config =
        {
          file,
          config,
          prefix,
        }:
        ''
          In module `${file}', you're trying to define a value of type `${typeOf config}'
          rather than an attribute set for the option
          `${concatStringsSep "." prefix}'!

          This usually happens if `${concatStringsSep "." prefix}' has option
          definitions inside that are not matched. Please check how to properly define
          this option by e.g. referring to `man 5 configuration.nix'!
        '';

      /**
        When load a value with a (wrong) _type as a module
      */
      not_a_module =
        {
          fallbackFile,
          value,
          _type,
          expectedClass ? null,
          prefix,
        }:
        paragraphs (
          [
            ''
              Expected a module, but found a value of type ${warn (escapeNixString _type)}${into_fallback_file_maybe fallbackFile}${into_prefix_maybe prefix}.
              A module is typically loaded by adding it to the ${code "imports = [ ... ];"} attribute of an existing module, or in the ${code "modules = [ ... ];"} argument of various functions.
              Please make sure that each of the list items is a module, and not a different kind of value.
            ''
          ]
          ++ (optionalMatch {
            "configuration" = trim ''
              If you really mean to import this configuration, instead please only import the modules that make up the configuration.
              You may have to create a `let` binding, file or attribute to give yourself access to the relevant modules.
              While loading a configuration into the module system is a very sensible idea, it can not be done cleanly in practice.
            '';
            # ^^ Extended explanation: That's because a finalized configuration is more than just a set of modules. For instance, it has its own `specialArgs` that, by the nature of `specialArgs` can't be loaded through `imports` or the the `modules` argument. So instead, we have to ask you to extract the relevant modules and use those instead. This way, we keep the module system comparatively simple, and hopefully avoid a bad surprise down the line.

            "flake" = lines (
              [
                (trim ''
                  Perhaps you forgot to select an attribute name?
                  Instead of, for example,
                      ${warn "inputs.someflake"}
                  you need to write something like
                      ${warn "inputs.someflake"}${
                        if expectedClass == null then
                          good ".modules.someApp.default"
                        else
                          good ".modules.${expectedClass}.default"

                      }
                '')
              ]
              ++ optionalMatch {
                # We'll add no more than 5 custom suggestions here.
                # Please switch to `.modules.${class}` in your Module System application.
                "nixos" = trim ''
                  or
                      ${warn "inputs.someflake"}${good ".nixosModules.default"}
                '';
                "darwin" = trim ''
                  or
                      ${warn "inputs.someflake"}${good ".darwinModules.default"}
                '';
              } expectedClass
            );
          } _type)
        );
    };

in
private
// {
  # NOTE: not all of these functions are necessarily public interfaces; some
  #       are just needed by types.nix, but are not meant to be consumed
  #       externally.
  inherit
    defaultOrderPriority
    defaultOverridePriority
    doRename
    evalModules
    evalOptionValue # for use by lib.types
    filterOverrides
    filterOverrides'
    fixMergeModules
    fixupOptionType # should be private?
    importApply
    importJSON
    importTOML
    mapAttrsOfSubmodule
    mapDefinitionValue
    mergeDefinitions
    mergeAttrDefinitionsWithPrio
    mergeOptionDecls # should be private?
    mkAfter
    mkAliasAndWrapDefinitions
    mkAliasAndWrapDefsWithPriority
    mkAliasDefinitions
    mkAliasIfDef
    mkAliasOptionModule
    mkAliasOptionModuleMD
    mkAssert
    mkBefore
    mkChangedOptionModule
    mkDefault
    mkDefinition
    mkDerivedConfig
    mkFixStrictness
    mkForce
    mkIf
    mkImageMediaOverride
    mkMerge
    mkMergedOptionModule
    mkOptionDefault
    mkOrder
    mkOverride
    mkRemovedOptionModule
    mkRenamedOptionModule
    mkRenamedOptionModuleWith
    mkVMOverride
    setDefaultModuleLocation
    sortProperties
    ;
}
