{
  lib,
  lua,
  lua5_1,
  toVimPlugin,
}:
let
  lua = lua5_1;
  # sanitizeDerivationName
  normalizeName = lib.replaceStrings [ "." ] [ "-" ];
in

# function to create vim plugin from lua packages that are already packaged in
# luaPackages
{
  # the lua derivation to convert into a neovim plugin
  luaAttr ? (lua.pkgs.${normalizeName attrs.pname}),
  ...
}@attrs:
let
  originalLuaDrv =
    if (lib.typeOf luaAttr == "string") then
      lib.warn
        "luaAttr as string is deprecated since September 2024. Pass a lua derivation directly ( e.g., `buildNeovimPlugin { luaAttr = lua.pkgs.plenary-nvim; }`)"
        lua.pkgs.${normalizeName luaAttr}
    else
      luaAttr;

  luaDrv = originalLuaDrv.overrideAttrs (old: {
    version = attrs.version or old.version;
    __intentionallyOverridingVersion = true;
    rockspecVersion = old.rockspecVersion;
    luarocksConfig = (old.luarocksConfig or { }) // {
      # to create a flat hierarchy
      lua_modules_path = "lua";
      # neovim expects C modules to also be in the lua directory
      lib_modules_path = "lua";
    };
  });

  finalDrv = toVimPlugin (
    luaDrv.overrideAttrs (
      old:
      attrs
      // {
        nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [
          lua.pkgs.luarocksMoveDataFolder
        ];
        version =
          if attrs ? version then
            "${originalLuaDrv.version}-unstable-${attrs.version}"
          else
            originalLuaDrv.version;
        __intentionallyOverridingVersion = true;
      }
    )
  );
in
finalDrv
