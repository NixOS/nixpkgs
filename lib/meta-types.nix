{ lib }:
# Simple internal type checks for meta.
# This file is only intended for internal nixpkgs use.
# It is not a stable interface and may be changed arbitrarily.
#
# TODO: add a method to the module system types
#       see https://github.com/NixOS/nixpkgs/pull/273935#issuecomment-1854173100
let
  inherit (lib)
    isString
    isInt
    isAttrs
    isList
    isDerivation
    all
    any
    attrNames
    attrValues
    catAttrs
    concatMap
    isFunction
    isBool
    concatStringsSep
    concatMapStringsSep
    isFloat
    elem
    mapAttrs
    ;
  isTypeDef = t: isAttrs t && t ? name && isString t.name && t ? verify && isFunction t.verify;
in
lib.fix (self: {

  /*
    `errors type "<context>" value` gives a list of string error messages,
    each prefixed with "<context>: ", for why `value` is not of type `type`

    Only use this if `type.verify value` is false

    Types can override this by specifying their own `type.errors = ctx: value:` attribute

    This is intentionally not tied into `type.verify`,
    in order to keep the successful path as fast as possible with minimal allocations
  */
  errors =
    t:
    t.errors or (ctx: v: [
      "${ctx}: Invalid value; expected ${t.name}, got\n    ${
        lib.generators.toPretty { indent = "    "; } v
      }"
    ]);

  string = {
    name = "string";
    verify = isString;
  };
  str = self.string; # Type alias

  any = {
    name = "any";
    verify = _: true;
  };

  int = {
    name = "int";
    verify = isInt;
  };

  unsigned = {
    name = "unsigned int";
    verify = v: isInt v && v >= 0;
  };

  float = {
    name = "float";
    verify = isFloat;
  };

  bool = {
    name = "bool";
    verify = isBool;
  };

  attrs = {
    name = "attrs";
    verify = isAttrs;
  };

  list = {
    name = "list";
    verify = isList;
  };

  null = {
    name = "null";
    verify = v: v == null;
  };

  attrsOf =
    t:
    assert isTypeDef t;
    let
      inherit (t) verify;
    in
    {
      name = "attrsOf<${t.name}>";
      verify =
        # attrsOf<any> can be optimised to just isAttrs
        if t == self.any then isAttrs else attrs: isAttrs attrs && all verify (attrValues attrs);
      errors =
        ctx: attrs:
        if !isAttrs attrs then
          self.errors self.attrs ctx attrs
        else
          concatMap (
            name: lib.optionals (!verify attrs.${name}) (self.errors t "${ctx}.${name}" attrs.${name})
          ) (attrNames attrs);
    };

  derivation = {
    name = "derivation";
    verify = isDerivation;
  };

  listOf =
    t:
    assert isTypeDef t;
    let
      inherit (t) verify;
    in
    {
      name = "listOf<${t.name}>";
      verify =
        # listOf<any> can be optimised to just isList
        if t == self.any then isList else v: isList v && all verify v;
      errors =
        ctx: v:
        if !isList v then
          self.errors self.list ctx v
        else
          lib.concatMap ({ valid, errors }: errors) (
            lib.filter ({ valid, errors }: !valid) (
              lib.imap0 (i: el: {
                valid = verify el;
                errors = self.errors t "${ctx}.${toString i}" el;
              }) v
            )
          );
    };

  union =
    types:
    assert all isTypeDef types;
    let
      # Store a list of functions so we don't have to pay the cost of attrset lookups at runtime.
      funcs = catAttrs "verify" types;
    in
    {
      name = "union<${concatStringsSep "," (catAttrs "name" types)}>";
      verify = v: any (func: func v) funcs;
    };

  intersection =
    types:
    assert all isTypeDef types;
    let
      # Store a list of functions so we don't have to pay the cost of attrset lookups at runtime.
      funcs = catAttrs "verify" types;
    in
    {
      name = "intersection<${concatStringsSep "," (catAttrs "name" types)}>";
      verify = v: all (func: func v) funcs;
    };

  either =
    t1: t2:
    assert isTypeDef t1 && isTypeDef t2;
    let
      # Store the functions directly so we don't have to pay the cost of attrset lookups at runtime.
      v1 = t1.verify;
      v2 = t2.verify;
    in
    {
      name = "either<${t1.name},${t2.name}>";
      verify = v: v1 v || v2 v;
    };

  both =
    t1: t2:
    assert isTypeDef t1 && isTypeDef t2;
    let
      # Store the functions directly so we don't have to pay the cost of attrset lookups at runtime.
      v1 = t1.verify;
      v2 = t2.verify;
    in
    {
      name = "both<${t1.name},${t2.name}>";
      verify = v: v1 v && v2 v;
    };

  not =
    t:
    assert isTypeDef t;
    let
      inherit (t) verify;
    in
    {
      name = "not<${t.name}>";
      verify = v: !(verify v);
    };

  enum =
    values:
    assert isList values;
    {
      name = if all isString values then "enum<${concatStringsSep "," values}>" else "enum";
      verify = v: elem v values;
    };

  record =
    fields:
    assert isAttrs fields && all isTypeDef (attrValues fields);
    let
      # Map attrs directly to the verify function for performance
      fieldVerifiers = mapAttrs (_: t: t.verify) fields;
    in
    {
      name = "record";
      verify = v: isAttrs v && all (k: fieldVerifiers ? ${k} && fieldVerifiers.${k} v.${k}) (attrNames v);
      errors =
        ctx: v:
        if !isAttrs v then
          self.errors self.attrs ctx v
        else
          concatMap (
            k:
            if fieldVerifiers ? ${k} then
              lib.optionals (!fieldVerifiers.${k} v.${k}) (self.errors fields.${k} "${ctx}.${k}" v.${k})
            else
              [
                "${ctx}: key '${k}' is unrecognized; expected one of: \n  [${
                  concatMapStringsSep ", " (x: "'${x}'") (attrNames fields)
                }]"
              ]
          ) (attrNames v);
    };

  # TODO: unify this with lib/tests/maintainer-module.nix.
  # See https://github.com/NixOS/nixpkgs/pull/273935#issuecomment-1854173100
  maintainer = self.record {
    name = self.str;
    github = self.str;
    githubId = self.unsigned;
    email = self.str;
    matrix = self.str;
    keys = self.listOf (
      self.record {
        fingerprint = self.str;
      }
    );
  };

  team = self.record {
    members = self.listOf self.maintainer;
    scope = self.str;
    shortName = self.str;
    enableFeatureFreezePing = self.bool;
    github = self.str;
    githubId = self.unsigned;
    githubMaintainers = self.listOf self.maintainer;
  };
})
