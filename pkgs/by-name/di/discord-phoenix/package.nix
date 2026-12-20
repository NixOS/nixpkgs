{
  lib,
  stdenvNoCC,
  callPackage,
  fetchurl,
  pname ? "discord-phoenix",
  channel ? null,
  # One argument per item. On Darwin this only affects the CLI wrapper
  commandLineArgs ? [ ],
  useFHSEnv ? stdenvNoCC.hostPlatform.isLinux,
}:

let
  sources = lib.importJSON ./sources.json;
  inherit (stdenvNoCC.hostPlatform) system isDarwin;

  # Only the unqualified package falls back when stable is unavailable
  channels =
    if channel == null then
      [
        "stable"
        "development"
      ]
    else
      [ channel ];
  selectedChannel = lib.findFirst (
    release: sources ? ${release}.${system}
  ) (builtins.head channels) channels;
  source =
    sources.${selectedChannel}.${system}
      or (throw "discord-phoenix: no ${selectedChannel} build for ${system}");

  channelName = if selectedChannel == "ptb" then "PTB" else lib.toSentenceCase selectedChannel;
  desktopName =
    if pname == "discord-phoenix" then "Discord Phoenix" else "Discord Phoenix ${channelName}";

  common = {
    inherit pname;
    inherit (source) version;
    src = fetchurl {
      inherit (source) url hash;
      name = "discord-phoenix-${selectedChannel}-${source.version}-${system}.distro";
    };
    passthru = {
      inherit selectedChannel source;
    }
    // lib.optionalAttrs (channel == null) {
      updateScript = {
        command = ./update.sh;
        supportedFeatures = [ "commit" ];
      };
    };
    meta = {
      description = "Discord's native desktop client (${selectedChannel} channel)";
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      maintainers = with lib.maintainers; [
        _4evy
        olduser101
        ramdoys
        sophiebsw
      ];
      platforms = lib.unique (
        lib.concatMap (release: builtins.attrNames (sources.${release} or { })) channels
      );
      mainProgram = pname;
    };
  };

  platformArgs = {
    inherit common desktopName;
    # Keep launcher flags out of binary preparation, but honor src overrides
    payloadAttrs = finalAttrs: {
      name = "${finalAttrs.pname}-payload-${finalAttrs.version}";
      # Keep channel-specific allowUnfreePredicate rules effective
      inherit (finalAttrs) pname version src;
      meta = { inherit (finalAttrs.meta) license platforms sourceProvenance; };
    };
    # --add-flags would split arguments containing whitespace on Darwin
    wrapperArgs = lib.concatMapStringsSep " " (
      arg: "--add-flag ${lib.escapeShellArg arg}"
    ) commandLineArgs;
  };
in
assert lib.assertMsg (
  !useFHSEnv || stdenvNoCC.hostPlatform.isLinux
) "discord-phoenix: useFHSEnv is Linux-only";
assert lib.assertMsg (
  builtins.isList commandLineArgs && builtins.all builtins.isString commandLineArgs
) "discord-phoenix: commandLineArgs must be a list of strings";
if isDarwin then
  callPackage ./darwin.nix platformArgs
else
  callPackage ./linux.nix (
    platformArgs
    // {
      inherit commandLineArgs useFHSEnv;
      launcher = "Discord${lib.optionalString (selectedChannel != "stable") channelName}";
    }
  )
