{
  lib,
  stdenv,
  discord-electron,
  discord-electron-ptb,
  discord-electron-canary,
  discord-electron-development,
}:
let
  variants = rec {
    x86_64-linux = {
      discord = rec {
        branch = "stable";
        binaryName = desktopName;
        desktopName = "Discord";
        self = discord-electron;
      };
      discord-ptb = {
        branch = "ptb";
        binaryName = "DiscordPTB";
        desktopName = "Discord PTB";
        self = discord-electron-ptb;
      };
      discord-canary = {
        branch = "canary";
        binaryName = "DiscordCanary";
        desktopName = "Discord Canary";
        self = discord-electron-canary;
      };
      discord-development = {
        branch = "development";
        binaryName = "DiscordDevelopment";
        desktopName = "Discord Development";
        self = discord-electron-development;
      };
    };
    aarch64-darwin = {
      discord = rec {
        branch = "stable";
        binaryName = desktopName;
        desktopName = "Discord";
        self = discord-electron;
      };
      discord-ptb = rec {
        branch = "ptb";
        binaryName = desktopName;
        desktopName = "Discord PTB";
        self = discord-electron-ptb;
      };
      discord-canary = rec {
        branch = "canary";
        binaryName = desktopName;
        desktopName = "Discord Canary";
        self = discord-electron-canary;
      };
      discord-development = rec {
        branch = "development";
        binaryName = desktopName;
        desktopName = "Discord Development";
        self = discord-electron-development;
      };
    };

    default = x86_64-linux; # Used for unsupported platforms, so we can return *something* there.
  };

  meta = {
    description = "All-in-one cross-platform voice and text chat for gamers";
    downloadPage = "https://discordapp.com/download";
    homepage = "https://discordapp.com/";
    license = lib.licenses.unfree;
    mainProgram = "discord";
    maintainers = with lib.maintainers; [
      artturin
      _4evy
      infinidoge
      jopejoe1
      Scrumplex
      sophiebsw
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };

  sources = lib.importJSON ./sources.json;
in
lib.genAttrs [ "discord" "discord-ptb" "discord-canary" "discord-development" ] (
  pname:
  let
    args = (variants.${stdenv.hostPlatform.system} or variants.default).${pname};
    platformName = if stdenv.hostPlatform.isDarwin then "osx" else "linux";
    source = sources."${platformName}-${args.branch}";
  in
  args
  // {
    inherit source;
    meta = meta // {
      mainProgram = args.binaryName;
    };
  }
)
