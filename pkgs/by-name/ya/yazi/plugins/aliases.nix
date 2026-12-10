# Deprecated aliases - for backward compatibility
lib: _final: prev:
let
  checkInPlugins =
    name: alias:
    if builtins.hasAttr name prev then throw "Alias ${name} is still in yaziPlugins" else alias;

  mapAliases = lib.mapAttrs checkInPlugins;
in
mapAliases {
  # keep-sorted start block=yes
  # keep-sorted end
}
