{
  stdenv,
  lib,
  fetchurl,
  callPackage,
  autoPatchelfHook,
  libsoup_3,
  webkitgtk_4_1,
  undmg,
}:
let
  pname = "keymapp";
  version = "2.2.3";

  sources = {
    aarch64-darwin = {
      url = "https://downloads.zsa.io/files/keymapp/${version}/Keymapp_${version}_universal.dmg";
      hash = "sha256-OBmBhi3a5Yb0UB1j8hsmGzn4AaFGRx0ApY5OpgwGwIs=";
    };
    x86_64-linux = {
      url = "https://downloads.zsa.io/files/keymapp/${version}/Keymapp_${version}_amd64.deb";
      hash = "sha256-G4XYLSUU/UkQy6LEv00NkbwcFPM6tAGXd6sxE7OBP/g=";
    };
  };
  src = fetchurl {
    inherit (sources.${stdenv.system} or (throw "Unsupported system: ${stdenv.system}")) url hash;
  };

  meta = {
    homepage = "https://www.zsa.io/flash/";
    description = "Application for ZSA keyboards";
    maintainers = with lib.maintainers; [
      afh
      jankaifer
      shawn8901
    ];
    platforms = [ "x86_64-linux" ] ++ lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.unfree;
  };

in
if stdenv.hostPlatform.isDarwin then
  callPackage ./darwin.nix {
    inherit
      pname
      version
      src
      meta
      undmg
      ;
  }
else
  callPackage ./linux.nix {
    inherit
      pname
      version
      src
      meta
      libsoup_3
      webkitgtk_4_1
      autoPatchelfHook
      ;
  }
