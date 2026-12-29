{ lib, pkgs, ... }:
let
  inherit (lib)
    concatLines
    concatStringsSep
    mapAttrsToList
    pipe
    types
    ;
  inherit (types)
    attrsOf
    bool
    either
    int
    listOf
    oneOf
    path
    str
    ;

  scalar =
    oneOf [
      str
      path
      int
      bool
    ]
    // {
      description = "pounce value (string, path, int or bool)";
    };

  vector = listOf scalar // {
    description = "list of ${scalar.description}";
  };

  type = attrsOf (either scalar vector);

  serializeBool = k: v: if v then k else null;
  serializeList = k: v: serializeKeyVal k (concatStringsSep "," v);
  serializeKeyVal = k: v: "${k} = ${toString v}";

  generate =
    name: attrs:
    pipe attrs [
      (mapAttrsToList (
        k: v:
        if builtins.isBool v then
          serializeBool k v
        else if builtins.isList v then
          serializeList k v
        else
          serializeKeyVal k v
      ))
      concatLines
      (pkgs.writeText name)
    ];
in
{
  inherit type generate;
}
