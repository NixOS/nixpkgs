{
  lib,
  stdenvNoCC,
  callPackage,
  commandLineArgs ? "",
}:
let
  updateScript = {
    command = [ ./update.sh ];
    supportedFeatures = [ "commit" ];
  };

  meta = {
    description = "Official Notion desktop app";
    homepage = "https://www.notion.com/desktop";
    license = lib.licenses.unfree; # https://app.notion.com/terms
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      phanirithvij # linux maintenance
      pradyuman
      xiaoxiangmoe
    ];
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
in
if stdenvNoCC.hostPlatform.isDarwin then
  callPackage ./darwin/package.nix {
    inherit meta updateScript;
  }
else
  callPackage ./linux/package.nix {
    inherit commandLineArgs meta updateScript;
  }
