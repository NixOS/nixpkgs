{
  callPackage,
  fetchurl,
  lib,
  stdenvNoCC,
}:

let
  inherit (stdenvNoCC.hostPlatform) system;
  sources = import ./sources.nix { inherit fetchurl; };

  pname = "mistral-vibe-desktop";

  meta = {
    description = "Desktop app for Vibe, the AI coding agent by Mistral AI";
    longDescription = ''
      Vibe Desktop runs Vibe coding sessions on your machine or in a cloud
      sandbox, and lets you follow the agent's progress and review the changes
      it makes in one app. Local sessions share the agent engine and the
      session logs of the Vibe CLI.
    '';
    homepage = "https://mistral.ai/products/vibe/";
    downloadPage = "https://chat.mistral.ai/download";
    changelog = "https://docs.mistral.ai/resources/release-notes/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ nikopit ];
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "mistral-vibe-desktop";
    mainDarwinApp = "Vibe.app";
  };
in
callPackage (if stdenvNoCC.hostPlatform.isDarwin then ./darwin.nix else ./linux.nix) {
  inherit pname meta;
  inherit (sources.${system} or sources.x86_64-linux) version src;
}
