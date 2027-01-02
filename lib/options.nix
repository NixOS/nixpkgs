/**
  Module System option handling.
*/
{ lib }:

let
  inherit (lib)
    all
    concatLists
    concatMap
    concatMapStringsSep
    elem
    filter
    foldl'
    head
    tail
    isAttrs
    isBool
    isDerivation
    isFunction
    isInt
    isList
    isString
    length
    mapAttrs
    optional
    take
    ;
  inherit (lib.attrsets)
    attrByPath
    attrNames
    attrValues
    catAttrs
    foldlAttrs
    mapAttrs'
    mapAttrsToList
    nameValuePair
    optionalAttrs
    showAttrPath
    ;
  inherit (lib.strings)
    concatMapStrings
    concatStringsSep
    escapeURL
    hasPrefix
    isStringLike
    replaceStrings
    substring
    toLower
    ;
  inherit (lib.types)
    mkOptionType
    ;
  inherit (lib.lists)
    findFirstIndex
    last
    remove
    toList
    unique
    ;
  prioritySuggestion = ''
    Use `lib.mkForce value` or `lib.mkDefault value` to change the priority on any of these definitions.
  '';

  hasEmptyValueDefault =
    opt:
    ((opt.type or { }).emptyValue or { }) ? value && (opt.type or { }).getSubModules or null == null;

  hasOptionDefault = opt: opt ? defaultText || opt ? default || hasEmptyValueDefault opt;

  isJsonValue =
    v:
    let
      t = builtins.typeOf v;
    in
    elem t [
      "null"
      "bool"
      "int"
      "float"
      "string"
    ]
    || (t == "list" && all isJsonValue v)
    || (
      t == "set" && !isDerivation v && !isStringLike v && !v ? _type && all isJsonValue (attrValues v)
    );

  flattenAnyOf = list: unique (concatMap (s: if s ? anyOf then flattenAnyOf s.anyOf else [ s ]) list);

  escapeJsonPointer = s: escapeURL (replaceStrings [ "~" "/" ] [ "~0" "~1" ] s);

  rewriteRefs =
    old: new: v:
    if isAttrs v then
      mapAttrs (k: x: if k == "$ref" && x == old then new else rewriteRefs old new x) v
    else if isList v then
      map (rewriteRefs old new) v
    else
      v;

  primitiveTypes = {
    str = "string";
    nonemptystr = "string";
    singlelinestr = "string";
    separatedstring = "string";
    lines = "string";
    path = "string";
    package = "string";
    int = "integer";
    intbetween = "integer";
    unsignedint = "integer";
    positiveint = "integer";
    bool = "boolean";
    boolbyor = "boolean";
    float = "number";
    numberbetween = "number";
    numbernonnegative = "number";
    numberpositive = "number";
  };

  enumJsonTypes = {
    string = "string";
    int = "integer";
    bool = "boolean";
  };

  typeToSchema =
    mode:
    let
      mkLeaf = schema: {
        inherit schema;
        referenced = [ ];
        defs = { };
      };
      mkRef = d: {
        schema."$ref" = "#/$defs/${escapeJsonPointer d}";
      };
      combineAnyOf = results: {
        schema.anyOf = flattenAnyOf (map (r: r.schema) results);
        referenced = concatMap (r: r.referenced) results;
        defs = foldl' (acc: r: acc // r.defs) { } results;
      };
      go =
        seen: type: subDocs:
        let
          name = toLower (type.name or "");
          desc = type.description or (type.name or "");
          nested = type.nestedTypes or { };
          seenIdx = findFirstIndex (t: t == type) null seen;
          selfRef = "__ref__:${toString (length seen)}";
        in
        if desc != "" && seenIdx != null then
          let
            ref = "__ref__:${toString seenIdx}";
          in
          {
            schema."$ref" = ref;
            referenced = [ ref ];
            defs = { };
          }
        else
          let
            seen' = seen ++ [ type ];
            elemRes = if nested ? elemType then go seen' nested.elemType subDocs else mkLeaf { };
            subRes = {
              schema = subDocs.schema or subDocs;
              defs = subDocs.defs or { };
              referenced = subDocs.referenced or [ ];
            };

            primType =
              primitiveTypes.${name} or (
                if hasPrefix "strmatching " name || hasPrefix "passwdentry " name then
                  "string"
                else if hasPrefix "unsignedint" name || hasPrefix "signedint" name then
                  "integer"
                else
                  null
              );

            base =
              if primType != null then
                mkLeaf { type = primType; }
              else if name == "enum" then
                let
                  vals = type.functor.payload.values or [ ];
                  t = builtins.typeOf (head vals);
                in
                mkLeaf (
                  {
                    enum = vals;
                  }
                  // optionalAttrs (vals != [ ] && enumJsonTypes ? ${t} && all (v: builtins.typeOf v == t) vals) {
                    type = enumJsonTypes.${t};
                  }
                )
              else if name == "nullor" then
                if
                  elemRes.schema ? type && isString elemRes.schema.type && attrNames elemRes.schema == [ "type" ]
                then
                  elemRes
                  // {
                    schema.type = [
                      elemRes.schema.type
                      "null"
                    ];
                  }
                else
                  combineAnyOf [
                    (mkLeaf { type = "null"; })
                    elemRes
                  ]
              else if name == "either" then
                combineAnyOf [
                  (go seen' nested.left { })
                  (go seen' nested.right { })
                ]
              else if name == "coercedto" then
                if mode == "output" then
                  go seen' nested.finalType subDocs
                else
                  combineAnyOf [
                    (go seen' nested.coercedType { })
                    (go seen' nested.finalType subDocs)
                  ]
              else if name == "listof" then
                elemRes
                // {
                  schema = {
                    type = "array";
                    items = elemRes.schema;
                  };
                }
              else if name == "attrsof" || name == "lazyattrsof" then
                elemRes
                // {
                  schema = {
                    type = "object";
                    additionalProperties = elemRes.schema;
                  };
                }
              else if name == "attrs" then
                mkLeaf {
                  type = "object";
                  additionalProperties = true;
                }
              else if name == "attrtag" then
                subRes
                // {
                  schema.oneOf = mapAttrsToList (tagName: tagSchema: {
                    type = "object";
                    properties.${tagName} = tagSchema;
                    required = [ tagName ];
                    additionalProperties = false;
                  }) (subRes.schema.properties or { });
                }
              else if name == "submodule" then
                let
                  rawFf = nested.freeformType or null;
                  ffType =
                    if rawFf != null && toLower (rawFf.name or "") == "nullor" && rawFf.nestedTypes ? elemType then
                      rawFf.nestedTypes.elemType
                    else
                      rawFf;
                  ffRes = if ffType != null then go seen' ffType { } else mkLeaf { };
                in
                {
                  schema = {
                    type = "object";
                  }
                  // subRes.schema
                  // {
                    additionalProperties = if ffType == null then false else ffRes.schema.additionalProperties or true;
                  };
                  defs = subRes.defs // ffRes.defs;
                  referenced = subRes.referenced ++ ffRes.referenced;
                }
              else if name == "functionto" then
                mkLeaf { }
              else if nested ? elemType then
                elemRes
              else
                subRes;
          in
          if desc != "" && elem selfRef base.referenced then
            let
              hash = substring 0 8 (
                builtins.hashString "sha256" (builtins.toJSON (rewriteRefs selfRef "$self" base.schema))
              );
              key = "${hash}-${desc}";
              ref = (mkRef key).schema."$ref";
            in
            {
              schema."$ref" = ref;
              referenced = remove selfRef base.referenced;
              defs = rewriteRefs selfRef ref (
                base.defs
                // {
                  ${key} = base.schema;
                }
              );
            }
          else
            base;
    in
    go [ ];
in
rec {

  /**
    Returns true when the given argument `a` is an option

    # Inputs

    `a`
    : Any value to check whether it is an option

    # Examples
    :::{.example}
    ## `lib.options.isOption` usage example

    ```nix
    isOption 1             // => false
    isOption (mkOption {}) // => true
    ```

    :::

    # Type

    ```
    isOption :: Any -> Bool
    ```
  */
  isOption = lib.isType "option";

  /**
    Creates an Option declaration for use with the module system.

    # Inputs

    Attribute set
    : containing none or some of the following attributes.

      `default`
      : Optional default value used when no definition is given in the configuration.

      `defaultText`
      : Substitute for documenting the `default`, if evaluating the default value during documentation rendering is not possible.
      : Can be any nix value that evaluates.
      : Usage with `lib.literalMD`, `lib.literalExpression`, or `lib.literalCode` is supported

      `example`
      : Optional example value used in the manual.
      : Can be any nix value that evaluates.
      : Usage with `lib.literalMD`, `lib.literalExpression`, or `lib.literalCode` is supported

      `description`
      : Optional string describing the option. This is required if option documentation is generated.

      `relatedPackages`
      : Optional related packages used in the manual (see `genRelatedPackages` in `../nixos/lib/make-options-doc/default.nix`).

      `type`
      : Optional option type, providing type-checking and value merging.

      `apply`
      : Optional function that converts the option value to something else.

      `internal`
      : Optional boolean indicating whether the option is for NixOS developers only.

      `visible`
      : Optional, whether the option and/or sub-options show up in the manual.
        Use false to hide the option and any sub-options from submodules.
        Use "shallow" to hide only sub-options.
        Use "transparent" to hide this option, but not its sub-options.
        Default: true.

      `readOnly`
      : Optional boolean indicating whether the option can be set only once.

    # Examples
    :::{.example}
    ## `lib.options.mkOption` usage example

    ```nix
    mkOption { }
    # => Empty option; type = types.anything

    mkOption { default = "foo"; }
    # => Same as above, with a default value
    ```

    :::
  */
  mkOption =
    {
      default ? null,
      defaultText ? null,
      example ? null,
      description ? null,
      relatedPackages ? null,
      type ? null,
      apply ? null,
      internal ? null,
      visible ? null,
      readOnly ? null,
    }@attrs:
    attrs // { _type = "option"; };

  /**
    Creates an option declaration with a default value of `false`, and can be defined to `true`.

    # Inputs

    `name`

    : Name for the created option

    # Examples
    :::{.example}
    ## `lib.options.mkEnableOption` usage example

    ```nix
    # module
    let
      eval = lib.evalModules {
        modules = [
          {
            options.foo.enable = mkEnableOption "foo";

            config.foo.enable = true;
          }
        ];
      };
    in
    eval.config
    => { foo.enable = true; }
    ```

    :::
  */
  mkEnableOption =
    name:
    mkOption {
      default = false;
      example = true;
      description = "Whether to enable ${name}.";
      type = lib.types.bool;
    };

  /**
    Creates an Option attribute set for an option that specifies the
    package a module should use for some purpose.

    The package is specified in the third argument under `default` as a list of strings
    representing its attribute path in nixpkgs (or another package set).
    Because of this, you need to pass nixpkgs itself (usually `pkgs` in a module;
    alternatively to nixpkgs itself, another package set) as the first argument.

    If you pass another package set you should set the `pkgsText` option.
    This option is used to display the expression for the package set. It is `"pkgs"` by default.
    If your expression is complex you should parenthesize it, as the `pkgsText` argument
    is usually immediately followed by an attribute lookup (`.`).

    The second argument may be either a string or a list of strings.
    It provides the display name of the package in the description of the generated option
    (using only the last element if the passed value is a list)
    and serves as the fallback value for the `default` argument.

    To include extra information in the description, pass `extraDescription` to
    append arbitrary text to the generated description.

    You can also pass an `example` value, either a literal string or an attribute path.

    The `default` argument can be omitted if the provided name is
    an attribute of pkgs (if `name` is a string) or a valid attribute path in pkgs (if `name` is a list).
    You can also set `default` to just a string in which case it is interpreted as an attribute name
    (a singleton attribute path, if you will).

    If you wish to explicitly provide no default, pass `null` as `default`.

    If you want users to be able to set no package, pass `nullable = true`.
    In this mode a `default = null` will not be interpreted as no default and is interpreted literally.

    # Inputs

    `pkgs`

    : Package set (an instantiation of nixpkgs such as pkgs in modules or another package set)

    `name`

    : Name for the package, shown in option description

    Structured function argument
    : Attribute set containing the following attributes.

      `nullable`
      : Optional whether the package can be null, for example to disable installing a package altogether. Default: `false`

      `default`
      : Optional attribute path where the default package is located. Default: `name`
        If omitted will be copied from `name`

      `example`
      : Optional string or an attribute path to use as an example. Default: `null`

      `extraDescription`
      : Optional additional text to include in the option description. Default: `""`

      `pkgsText`
      : Optional representation of the package set passed as pkgs. Default: `"pkgs"`

    # Type

    ```
    mkPackageOption :: Pkgs -> (String | [String]) -> { nullable? :: Bool; default? :: String | [String]; example? :: Null | String | [String]; extraDescription? :: String; pkgsText? :: String; } -> Option
    ```

    # Examples
    :::{.example}
    ## `lib.options.mkPackageOption` usage example

    ```nix
    mkPackageOption pkgs "hello" { }
    => { ...; default = pkgs.hello; defaultText = literalExpression "pkgs.hello"; description = "The hello package to use."; type = package; }

    mkPackageOption pkgs "GHC" {
      default = [ "ghc" ];
      example = "pkgs.haskellPackages.ghc.withPackages (hkgs: [ hkgs.primes ])";
    }
    => { ...; default = pkgs.ghc; defaultText = literalExpression "pkgs.ghc"; description = "The GHC package to use."; example = literalExpression "pkgs.haskellPackages.ghc.withPackages (hkgs: [ hkgs.primes ])"; type = package; }

    mkPackageOption pkgs [ "python3Packages" "pytorch" ] {
      extraDescription = "This is an example and doesn't actually do anything.";
    }
    => { ...; default = pkgs.python3Packages.pytorch; defaultText = literalExpression "pkgs.python3Packages.pytorch"; description = "The pytorch package to use. This is an example and doesn't actually do anything."; type = package; }

    mkPackageOption pkgs "nushell" {
      nullable = true;
    }
    => { ...; default = pkgs.nushell; defaultText = literalExpression "pkgs.nushell"; description = "The nushell package to use."; type = nullOr package; }

    mkPackageOption pkgs "coreutils" {
      default = null;
    }
    => { ...; description = "The coreutils package to use."; type = package; }

    mkPackageOption pkgs "dbus" {
      nullable = true;
      default = null;
    }
    => { ...; default = null; description = "The dbus package to use."; type = nullOr package; }

    mkPackageOption pkgs.javaPackages "OpenJFX" {
      default = "openjfx20";
      pkgsText = "pkgs.javaPackages";
    }
    => { ...; default = pkgs.javaPackages.openjfx20; defaultText = literalExpression "pkgs.javaPackages.openjfx20"; description = "The OpenJFX package to use."; type = package; }
    ```

    :::
  */
  mkPackageOption =
    pkgs: name:
    {
      nullable ? false,
      default ? name,
      example ? null,
      extraDescription ? "",
      pkgsText ? "pkgs",
    }:
    let
      name' = if isList name then last name else name;
      default' = toList default;
      defaultText = showAttrPath default';
      defaultValue = attrByPath default' (throw "${defaultText} cannot be found in ${pkgsText}") pkgs;
      defaults =
        if default != null then
          {
            default = defaultValue;
            defaultText = literalExpression "${pkgsText}.${defaultText}";
          }
        else
          optionalAttrs nullable {
            default = null;
          };
    in
    mkOption (
      defaults
      // {
        description =
          "The ${name'} package to use." + (if extraDescription == "" then "" else " ") + extraDescription;
        type = with lib.types; (if nullable then nullOr else lib.id) package;
      }
      // optionalAttrs (example != null) {
        example = literalExpression (
          if isList example then "${pkgsText}.${showAttrPath example}" else example
        );
      }
    );

  /**
    This option accepts arbitrary definitions, but it does not produce an option value.

    This is useful for sharing a module across different module sets
    without having to implement similar features as long as the
    values of the options are not accessed.

    # Inputs

    `attrs`

    : Attribute set whose attributes override the argument to `mkOption`.
  */
  mkSinkUndeclaredOptions =
    attrs:
    mkOption (
      {
        internal = true;
        visible = false;
        default = false;
        description = "Sink for option definitions.";
        type = mkOptionType {
          name = "sink";
          check = x: true;
          merge = loc: defs: false;
        };
        apply = x: throw "Option value is not readable because the option is not declared.";
      }
      // attrs
    );

  /**
    A merge function that merges multiple definitions of an option into a single value

    :::{.caution}
    This function is used as the default merge operation in `lib.types.mkOptionType`. In most cases, explicit usage of this function is unnecessary.
    :::

    # Inputs

    `loc`
    : location of the option in the configuration as a list of strings.

      e.g. `["boot" "loader "grub" "enable"]`

    `defs`
    : list of definition values and locations.

      e.g. `[ { file = "/foo.nix"; value = 1; } { file = "/bar.nix"; value = 2 } ]`

    # Example
    :::{.example}
    ## `lib.options.mergeDefaultOption` usage example

    ```nix
    myType = mkOptionType {
      name = "myType";
      merge = mergeDefaultOption; # <- This line is redundant. It is the default already.
    };
    ```

    :::

    # Merge behavior

    Merging requires all definition values to have the same type.

    - If all definitions are booleans, the result of a `foldl'` with the `or` operation is returned.
    - If all definitions are strings, they are concatenated. (`lib.concatStrings`)
    - If all definitions are integers and all are equal, the first one is returned.
    - If all definitions are lists, they are concatenated. (`++`)
    - If all definitions are attribute sets, they are merged. (`lib.mergeAttrs`)
    - If all definitions are functions, the first function is applied to the result of the second function. (`f -> x: f x`)
    - Otherwise, an error is thrown.
  */
  mergeDefaultOption =
    loc: defs:
    let
      list = getValues defs;
    in
    if length list == 1 then
      head list
    else if all isFunction list then
      x: mergeDefaultOption loc (map (f: f x) list)
    else if all isList list then
      concatLists list
    else if all isAttrs list then
      foldl' lib.mergeAttrs { } list
    else if all isBool list then
      foldl' lib."or" false list
    else if all isString list then
      lib.concatStrings list
    else if all isInt list && all (x: x == head list) list then
      head list
    else
      throw "Cannot merge definitions of `${showOption loc}'. Definition values:${showDefs defs}";

  /**
    Require a single definition.

    ::: {.warning}
    Does not perform nested checks, as this does not run the merge function!
    :::
  */
  mergeOneOption = mergeUniqueOption { message = ""; };

  /**
    Require a single definition.

    ::: {.note}
    When the type is not checked completely by check, pass a merge function for further checking (of sub-attributes, etc).
    :::

    # Inputs

    `loc`

    : 2\. Function argument

    `defs`

    : 3\. Function argument
  */
  mergeUniqueOption =
    {
      message,
      # WARNING: the default merge function assumes that the definition is a valid (option) value. You MUST pass a merge function if the return value needs to be
      #   - type checked beyond what .check does (which should be very little; only on the value head; not attribute values, etc)
      #   - if you want attribute values to be checked, or list items
      #   - if you want coercedTo-like behavior to work
      merge ? loc: defs: (head defs).value,
    }:
    loc: defs:
    if length defs == 1 then
      merge loc defs
    else
      assert length defs > 1;
      throw "The option `${showOption loc}' is defined multiple times while it's expected to be unique.\n${message}\nDefinition values:${showDefs defs}\n${prioritySuggestion}";

  /**
    "Merge" option definitions by checking that they all have the same value.

    # Inputs

    `loc`

    : 1\. Function argument

    `defs`

    : 2\. Function argument
  */
  mergeEqualOption =
    loc: defs:
    if defs == [ ] then
      abort "This case should never happen."
    # Returns early if we only have one element
    # This also makes it work for functions, because the foldl' below would try
    # to compare the first element with itself, which is false for functions
    else if length defs == 1 then
      (head defs).value
    else
      (foldl' (
        first: def:
        if def.value != first.value then
          throw "The option `${showOption loc}' has conflicting definition values:${
            showDefs [
              first
              def
            ]
          }\n${prioritySuggestion}"
        else
          first
      ) (head defs) (tail defs)).value;

  /**
    Extracts values of all `value` keys of the given list.

    # Type

    ```
    getValues :: [{ value :: a; ... }] -> [a]
    ```

    # Examples
    :::{.example}
    ## `getValues` usage example

    ```nix
    getValues [ { value = 1; } { value = 2; } ] // => [ 1 2 ]
    getValues [ ]                               // => [ ]
    ```

    :::
  */
  getValues = catAttrs "value";

  /**
    Extracts values of all `file` keys of the given list

    # Type

    ```
    getFiles :: [{ file :: a; ... }] -> [a]
    ```

    # Examples
    :::{.example}
    ## `getFiles` usage example

    ```nix
    getFiles [ { file = "file1"; } { file = "file2"; } ] // => [ "file1" "file2" ]
    getFiles [ ]                                         // => [ ]
    ```

    :::
  */
  getFiles = catAttrs "file";

  /**
    Transform a raw module option into a base documentation attribute set.

    # Inputs

    `opt`

    : An evaluated module option attribute set (e.g. from `evalModules`).

    # Type

    ```
    optionToDocItem :: Option -> AttrSet
    ```
  */
  optionToDocItem =
    opt:
    let
      name = showOption opt.loc;
      visible = opt.visible or true;
    in
    {
      description = opt.description or null;
      declarations = filter (x: x != unknownModule) opt.declarations;
      internal = opt.internal or false;
      visible = if isBool visible then visible else visible == "shallow";
      readOnly = opt.readOnly or false;
      type = opt.type.description or "unspecified";
    }
    // optionalAttrs (opt ? example) {
      example = builtins.addErrorContext "while evaluating the example of option `${name}`" (
        renderOptionValue opt.example
      );
    }
    // optionalAttrs (hasOptionDefault opt) {
      default =
        builtins.addErrorContext
          "while evaluating the ${
            if opt ? defaultText then "defaultText" else "default value"
          } of option `${name}`"
          (renderOptionValue (opt.defaultText or opt.default or opt.type.emptyValue.value));
    }
    // optionalAttrs (opt ? relatedPackages && opt.relatedPackages != null) {
      inherit (opt) relatedPackages;
    };

  /**
    Generic traversal algebra over a module option attribute set hierarchy.

    # Inputs

    `handlers`

    : An attribute set containing optional callback handlers (`onOption`, `onAttrSet`, `empty`).

    # Type

    ```
    foldOptionSet :: AttrSet -> (OptionSet | Option) -> Any
    ```
  */
  foldOptionSet =
    {
      onOption ?
        doc: subDocs: opt:
        empty,
      onAttrSet ? recurse: set: empty,
      empty ? { },
      ...
    }:
    let
      recurse =
        tree:
        if isOption tree then
          let
            v = tree.visible or true;
            subVisible = if isBool v then v else v == "transparent";
            ss = tree.type.getSubOptions tree.loc;
            subDocs = if subVisible && ss != { } then recurse ss else empty;
          in
          onOption (optionToDocItem tree) subDocs tree
        else
          onAttrSet recurse tree;
    in
    recurse;

  # Generate documentation template from the list of option declaration like
  # the set generated with filterOptionSets.
  optionAttrSetToDocList = optionAttrSetToDocList' [ ];

  optionAttrSetToDocList' =
    _: options:
    foldOptionSet {
      onOption =
        doc: subDocs: opt:
        [
          (
            {
              inherit (opt) loc;
              name = showOption opt.loc;
            }
            // doc
          )
        ]
        ++ subDocs;
      onAttrSet = recurse: set: concatMap recurse (attrValues set);
      empty = [ ];
    } options;

  /**
    Generate a JSON Schema (Draft 2020-12) attribute set from evaluated module options.
    Equivalent to `optionToDoc' { }`.

    # Type

    ```
    optionToDoc :: (OptionSet | Option) -> AttrSet
    ```
  */
  optionToDoc = optionToDoc' { };

  /**
    Generate a JSON Schema (Draft 2020-12) attribute set from evaluated module options
    using static option declarations (`getSubOptions`).

    `default` and `examples` only include JSON-serializable values so consumers can rely
    on them matching the declared `type` (taking the stricter reading of Draft 2020-12's
    `SHOULD`/`RECOMMENDED`). Non-JSON values, `literalExpression`, and `literalMD` remain
    in `x-defaultText`/`x-example`.

    Recursive types are placed in `$defs` as `<hash8>-<description>` (matching the
    `/nix/store/` naming convention) using an 8-character SHA-256 prefix of the schema
    shape with self-references replaced by a placeholder, so shared types like
    `lib.types.json` deduplicate while distinct same-description types do not collide.

    Non-JSON Nix types (`lines`, `path`, `package`) map to `string` as a best-effort
    fallback (`functionTo` is left unconstrained `{}`).

    # Inputs

    `mode` (optional, default `"input"`)

    : When `"input"`, only options without defaults are in `required` and `coercedTo` accepts both types.
      When `"output"`, all evaluated options are in `required` and `coercedTo` resolves to its final type.

    `xExtensions` (optional, default `true`)

    : When `true`, Nix-specific annotations are prefixed with `x-` following OpenAPI
      extension conventions. When `false`, bare attribute names are used.

      Emitted annotations (matching `optionAttrSetToDocList`):
      - `nixType`: original Nix type description (docs, search, IDEs).
      - `declarations`: source files declaring the option (docs, jump-to-definition).
      - `internal`: whether the option is internal (filtering in docs/forms).
      - `visible`: option visibility (`false` for `false`/`"transparent"`, `true` otherwise;
        note that all options are still emitted in `properties`/`required`, and only
        sub-option traversal is skipped when `visible` is `false` or `"shallow"`).
      - `readOnly`: Nix set-once constraint (not JSON Schema's non-editable `readOnly`).
      - `defaultText` / `example`: rendered Nix value or `literalExpression`/`literalMD`
        attrset (docs, highlighting, Markdown rendering).
      - `relatedPackages`: package metadata when set (docs, search).

    `options`

    : Evaluated module options attribute set (e.g. `(evalModules { ... }).options`).

    # Type

    ```
    optionToDoc' :: { mode ? String, xExtensions ? Bool } -> (OptionSet | Option) -> AttrSet
    ```
  */
  optionToDoc' =
    {
      mode ? "input",
      xExtensions ? true,
    }:
    assert elem mode [
      "input"
      "output"
    ];
    assert isBool xExtensions;
    options:
    let
      ext = name: if xExtensions then "x-${name}" else name;
      res = foldOptionSet {
        onOption =
          doc: subDocs: opt:
          let
            tRes = typeToSchema mode opt.type subDocs;
            defaultVal =
              if opt ? default then
                { inherit (opt) default; }
              else if !(opt ? defaultText) && hasEmptyValueDefault opt then
                { default = opt.type.emptyValue.value; }
              else
                { };
            extFields = {
              nixType = doc.type;
              inherit (doc)
                declarations
                internal
                readOnly
                visible
                ;
            }
            // optionalAttrs (doc ? default) { defaultText = doc.default; }
            // optionalAttrs (doc ? example) { inherit (doc) example; }
            // optionalAttrs (doc ? relatedPackages) { inherit (doc) relatedPackages; };
            schema =
              tRes.schema
              // optionalAttrs (doc.description != null) { inherit (doc) description; }
              // optionalAttrs (defaultVal ? default && isJsonValue defaultVal.default) defaultVal
              // optionalAttrs (opt ? example && isJsonValue opt.example) { examples = [ opt.example ]; }
              // mapAttrs' (n: nameValuePair (ext n)) extFields;
          in
          {
            inherit schema;
            inherit (tRes) defs;
          };
        onAttrSet =
          recurse: set:
          let
            clean = removeAttrs set [
              "_module"
              "_freeformOptions"
            ];
            childResults = mapAttrs (_: recurse) clean;
            req = filter (
              n:
              let
                opt = clean.${n};
              in
              isOption opt && (mode == "output" || !hasOptionDefault opt)
            ) (attrNames clean);
          in
          {
            schema = {
              type = "object";
              properties = mapAttrs (_: r: r.schema) childResults;
            }
            // optionalAttrs (req != [ ]) { required = req; };
            defs = foldlAttrs (
              acc: _: r:
              acc // r.defs
            ) { } childResults;
          };
        empty = {
          schema = { };
          defs = { };
        };
      } options;
    in
    {
      "$schema" = "https://json-schema.org/draft/2020-12/schema";
      "$defs" = res.defs;
    }
    // res.schema;

  /**
    This function recursively removes all derivation attributes from
    `x` except for the `name` attribute.

    This is to make the generation of `options.xml` much more
    efficient: the XML representation of derivations is very large
    (on the order of megabytes) and is not actually used by the
    manual generator.

    This function was made obsolete by `renderOptionValue` and is kept for
    compatibility with out-of-tree code.

    # Inputs

    `x`

    : 1\. Function argument
  */
  scrubOptionValue =
    x:
    if isDerivation x then
      {
        type = "derivation";
        drvPath = x.name;
        outPath = x.name;
        name = x.name;
      }
    else if isList x then
      map scrubOptionValue x
    else if isAttrs x then
      mapAttrs (n: v: scrubOptionValue v) (removeAttrs x [ "_args" ])
    else
      x;

  /**
    Ensures that the given option value (default or example) is a `_type`d string
    by rendering Nix values to `literalExpression`s.

    # Inputs

    `v`

    : 1\. Function argument
  */
  renderOptionValue =
    v:
    if v ? _type && v ? text then
      v
    else
      literalExpression (
        lib.generators.toPretty {
          multiline = true;
          allowPrettyValues = true;
        } v
      );

  /**
    For use in the `defaultText` and `example` option attributes. Causes the
    given string to be rendered verbatim in the documentation as Nix code. This
    is necessary for complex values, e.g. functions, or values that depend on
    other values or packages.

    # Examples
    :::{.example}
    ## `literalExpression` usage example

    ```nix
    llvmPackages = mkOption {
      type = types.str;
      description = ''
        Version of llvm packages to use for
        this module
      '';
      example = literalExpression ''
        llvmPackages = pkgs.llvmPackages_20;
      '';
    };
    ```

    :::

    # Inputs

    `text`

    : The text to render as a Nix expression
  */
  literalExpression =
    text:
    if !isString text then
      throw "literalExpression expects a string."
    else
      {
        _type = "literalExpression";
        inherit text;
      };

  /**
    For use in the `defaultText` and `example` option attributes. Causes the
    given string to be rendered verbatim in the documentation as a code
    block with the language bassed on the provided input tag.

    If you wish to render Nix code, please see `literalExpression`.

    # Examples
    :::{.example}
    ## `literalCode` usage example

    ```nix
    myPythonScript = mkOption {
      type = types.str;
      description = ''
        Example python script used by a module
      '';
      example = literalCode "python" ''
        print("Hello world!")
      '';
    };
    ```

    :::

    # Inputs

    `languageTag`

    : The language tag to use when producing the code block (i.e. `js`, `rs`, etc).

    `text`

    : The text to render as a Nix expression
  */
  literalCode =
    languageTag: text:
    lib.literalMD ''
      ```${languageTag}
      ${text}
      ```
    '';

  /**
    For use in the `defaultText` and `example` option attributes. Causes the
    given MD text to be inserted verbatim in the documentation, for when
    a `literalExpression` would be too hard to read.

    # Inputs

    `text`

    : 1\. Function argument
  */
  literalMD =
    text:
    if !isString text then
      throw "literalMD expects a string."
    else
      {
        _type = "literalMD";
        inherit text;
      };

  # Helper functions.

  /**
    Convert an option, described as a list of the option parts to a
    human-readable version.

    # Inputs

    `parts`

    : 1\. Function argument

    # Examples
    :::{.example}
    ## `showOption` usage example

    ```nix
    (showOption ["foo" "bar" "baz"]) == "foo.bar.baz"
      (showOption ["foo" "bar.baz" "tux"]) == "foo.\"bar.baz\".tux"
      (showOption ["windowManager" "2bwm" "enable"]) == "windowManager.\"2bwm\".enable"

    Placeholders will not be quoted as they are not actual values:
      (showOption ["foo" "*" "bar"]) == "foo.*.bar"
      (showOption ["foo" "<name>" "bar"]) == "foo.<name>.bar"
      (showOption ["foo" "<myPlaceholder>" "bar"]) == "foo.<myPlaceholder>.bar"
    ```

    :::
  */
  showOption =
    parts:
    let
      # If the part is a named placeholder of the form "<...>" don't escape it.
      # It may cause misleading escaping if somebody uses literally "<...>" in their option names.
      # This is the trade-off to allow for placeholders in option names.
      isNamedPlaceholder = builtins.match "<(.*)>";
      escapeOptionPart =
        part:
        if part == "*" || isNamedPlaceholder part != null then
          part
        else
          lib.strings.escapeNixIdentifier part;
    in
    (concatStringsSep ".") (map escapeOptionPart parts);
  showFiles = files: concatStringsSep " and " (map (f: "`${f}'") files);

  showDefs =
    defs:
    concatMapStrings (
      def:
      let
        # Pretty print the value for display, if successful
        prettyEval = builtins.tryEval (
          lib.generators.toPretty { } (
            lib.generators.withRecursion {
              depthLimit = 10;
              throwOnDepthLimit = false;
            } def.value
          )
        );
        # Split it into its lines
        lines = filter (v: !isList v) (builtins.split "\n" prettyEval.value);
        # Only display the first 5 lines, and indent them for better visibility
        value = concatStringsSep "\n    " (take 5 lines ++ optional (length lines > 5) "...");
        result =
          # Don't print any value if evaluating the value strictly fails
          if !prettyEval.success then
            ""
          # Put it on a new line if it consists of multiple
          else if length lines > 1 then
            ":\n    " + value
          else
            ": " + value;
      in
      "\n- In `${def.file}'${result}"
    ) defs;

  /**
    Pretty prints all option definition locations

    # Inputs

    `option`
    : The option to pretty print

    # Examples
    :::{.example}
    ## `lib.options.showOptionWithDefLocs` usage example

    ```nix
    showOptionWithDefLocs { loc = ["x" "y" ]; files = [ "foo.nix" "bar.nix" ];  }
    "x.y, with values defined in:\n  - foo.nix\n  - bar.nix\n"
    ```

    ```nix
    nix-repl> eval = lib.evalModules {
        modules = [
          {
            options = {
              foo = lib.mkEnableOption "foo";
            };
          }
        ];
      }

    nix-repl> lib.options.showOptionWithDefLocs eval.options.foo
    "foo, with values defined in:\n  - <unknown-file>\n"
    ```

    :::

    # Type

    ```
    showOptionWithDefLocs :: { files :: [String]; loc :: [String]; ... } -> String
    ```
  */
  showOptionWithDefLocs = opt: ''
    ${showOption opt.loc}, with values defined in:
    ${concatMapStringsSep "\n" (defFile: "  - ${defFile}") opt.files}
  '';

  unknownModule = "<unknown-file>";

}
