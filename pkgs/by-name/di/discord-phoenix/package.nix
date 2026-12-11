{
  lib,
  stdenvNoCC,
  callPackage,
  fetchurl,
  discord-phoenix,
  useFHSEnv ? true,
}:

let
  sources = lib.importJSON ./sources.json;
  source = sources.${stdenvNoCC.hostPlatform.system};
  platformArgs = {
    pname = "discord-phoenix";
    inherit (source) version;
    src = fetchurl {
      inherit (source) url hash;
      name = "discord-phoenix-${source.version}-${stdenvNoCC.hostPlatform.system}.distro";
    };
    passthru = {
      updateScript = ./update.sh;
      tests = lib.optionalAttrs stdenvNoCC.hostPlatform.isLinux {
        noFHSEnv = discord-phoenix.override { useFHSEnv = false; };
      };
    };
    meta = {
      description = "Discord's experimental native desktop client";
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      maintainers = [ lib.maintainers._4evy ];
      platforms = builtins.attrNames sources;
      mainProgram = "discord-phoenix";
    };
  };
in
if stdenvNoCC.hostPlatform.isDarwin then
  callPackage ./darwin.nix platformArgs
else
  callPackage ./linux.nix (platformArgs // { inherit useFHSEnv; })
