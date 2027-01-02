{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "strata-desktop";
  version = "0.2.30";

  src = fetchurl {
    url = "https://github.com/Niko1221/Strata/releases/download/v${version}/Strata-${version}-linux-x86_64.AppImage";
    hash = "sha256-A+95M+skQEkyaMoGkONdNEd+THa9740leeC69ctcb/I=";
  };

  licenseFile = fetchurl {
    url = "https://raw.githubusercontent.com/Niko1221/Strata/68d642db54d4e41054f74ff09d9d173dbcaa446d/LICENSE";
    hash = "sha256-lJubCq2nR2AGRp5Y7k/7Dg9owtkTfpCjVnV7YaCdN/A=";
  };

  contents = appimageTools.extract {
    inherit pname version src;

    # Keep signed engine updates and the helper-window bridge.
    postExtract = ''
      cd "$out/usr/lib/Strata"
      patch -p1 < ${./nix-managed-updates.patch}
    '';
  };
in
appimageTools.wrapAppImage {
  inherit
    pname
    version
    src
    contents
    ;

  extraInstallCommands = ''
    install -Dm644 "${licenseFile}" "$out/share/licenses/strata-desktop/LICENSE"
    install -Dm644 "${contents}/usr/share/applications/Strata.desktop" \
      "$out/share/applications/Strata.desktop"
    install -Dm644 "${contents}/usr/share/icons/hicolor/512x512/apps/strata-desktop.png" \
      "$out/share/icons/hicolor/512x512/apps/strata-desktop.png"
  '';

  meta = {
    description = "Desktop interface for running local language models with Strata";
    homepage = "https://github.com/Niko1221/Strata";
    changelog = "https://github.com/Niko1221/Strata/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "strata-desktop";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
}
