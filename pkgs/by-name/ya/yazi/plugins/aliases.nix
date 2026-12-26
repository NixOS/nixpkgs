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
  restore = throw "'yaziPlugins.restore' has been removed as the upstream project was deprecated on 2026-09-08"; # added 2026-12-10
  # keep-sorted end
}
