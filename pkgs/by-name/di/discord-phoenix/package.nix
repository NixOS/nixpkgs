{
  lib,
  stdenvNoCC,
  callPackage,
  fetchurl,
  pname ? "discord-phoenix",
  channel ? null,
  # One argument per item. On Darwin this only affects the CLI wrapper
  commandLineArgs ? [ ],
  useFHSEnv ? true,
}:

let
  sources = lib.importJSON ./sources.json;
  inherit (stdenvNoCC.hostPlatform) system;
  channels =
    if channel == null then
      [
        "stable"
        "development"
      ]
    else
      [ channel ];
  channelSources = release: sources.${release} or { };
  selectedChannel = lib.findFirst (
    release: (channelSources release) ? ${system}
  ) (builtins.head channels) channels;
  source =
    (channelSources selectedChannel).${system}
      or (throw "discord-phoenix: no ${selectedChannel} build for ${system}");
  channelName = if selectedChannel == "ptb" then "PTB" else lib.toSentenceCase selectedChannel;
  desktopName =
    if pname == "discord-phoenix" then "Discord Phoenix" else "Discord Phoenix ${channelName}";
  mkLinux =
    useFHSEnv:
    callPackage ./linux.nix (
      platformArgs
      // {
        inherit commandLineArgs useFHSEnv;
        launcher = "Discord${lib.optionalString (selectedChannel != "stable") channelName}";
      }
    );
  platformArgs = {
    inherit pname desktopName;
    wrapperArgs = lib.concatMapStringsSep " " (
      arg: "--add-flag ${lib.escapeShellArg arg}"
    ) commandLineArgs;
    inherit (source) version;
    src = fetchurl {
      inherit (source) url hash;
      name = "discord-phoenix-${selectedChannel}-${source.version}-${system}.distro";
    };
    passthru =
      lib.optionalAttrs (channel == null) {
        updateScript = {
          command = ./update.sh;
          supportedFeatures = [ "commit" ];
        };
      }
      // lib.optionalAttrs stdenvNoCC.hostPlatform.isLinux {
        tests.noFHSEnv = mkLinux false;
      };
    meta = {
      description = "Discord's native desktop client (${selectedChannel} channel)";
      homepage = "https://discord.com/";
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      maintainers = [ lib.maintainers._4evy ];
      platforms = lib.unique (
        lib.concatMap (release: builtins.attrNames (channelSources release)) channels
      );
      mainProgram = pname;
    };
  };
in
if stdenvNoCC.hostPlatform.isDarwin then
  callPackage ./darwin.nix platformArgs
else
  mkLinux useFHSEnv
