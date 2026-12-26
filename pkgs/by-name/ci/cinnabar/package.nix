{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
}:

let
  pname = "cinnabar";
  version = "0.3.5";
  urlBase = "https://github.com/cinnabar-mc/cinnabar/releases/download/v${version}";

  sources = {
    x86_64-linux = fetchurl {
      name = "Cinnabar-${version}-x86_64.AppImage";
      url = "${urlBase}/Cinnabar-x86_64.AppImage";
      hash = "sha256-NUABNqqcgZxJqkLJl3+O8LQAmUeW+5Qnr9U1qDlDvW0=";
    };
    aarch64-linux = fetchurl {
      name = "Cinnabar-${version}-aarch64.AppImage";
      url = "${urlBase}/Cinnabar-aarch64.AppImage";
      hash = "sha256-AjQO2SuzIuTamvzT8RvyHNs37WQ5K5mKMj1tlJRzG6g=";
    };
  };
in
appimageTools.wrapType2 (finalAttrs: {
  inherit pname version;

  src =
    sources.${stdenv.hostPlatform.system}
      or (throw "${stdenv.hostPlatform.system} is an unsupported platform");

  extraInstallCommands = ''
    install -Dm444 ${finalAttrs.contents}/cinnabar.desktop \
      $out/share/applications/cinnabar.desktop
    install -Dm444 ${finalAttrs.contents}/cinnabar.png \
      $out/share/pixmaps/cinnabar.png
  '';

  meta = {
    description = "Minecraft: Bedrock Edition desktop client";
    homepage = "https://github.com/cinnabar-mc/cinnabar";
    downloadPage = "https://github.com/cinnabar-mc/cinnabar/releases";
    mainProgram = "cinnabar";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.mkLicense {
      shortName = "polyform-noncommercial-1.0.0";
      fullName = "PolyForm Noncommercial License 1.0.0";
      url = "https://polyformproject.org/licenses/noncommercial/1.0.0/";
      free = false;
      redistributable = true;
    };
  };
})
