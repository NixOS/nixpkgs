{
  lib,
  appimageTools,
  stdenvNoCC,
  fetchurl,

  makeBinaryWrapper,
  undmg,
}:

let
  pname = "rebelle";
  version = "8.5.1";
  appname = "Rebelle ${lib.versions.major version}";

  inherit (stdenvNoCC.hostPlatform) system;

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://escapemotions1.b-cdn.net/products/rebelle/update/dl.php?filename=Rebelle_v${version}_Linux.AppImage";
        name = "Rebelle_v${version}_Linux.AppImage";
        hash = "sha256-fgXvncKFgXxH8PX+H3TKWvca5aw9bMthY3QhEB/QDAg=";
      };
      aarch64-darwin = fetchurl {
        url = "https://escapemotions1.b-cdn.net/products/rebelle/update/dl.php?filename=Rebelle_v${version}_MacOS_64bit.dmg";
        name = "Rebelle_v${version}_MacOS_64bit.dmg";
        hash = "sha256-+y2sNfV7f/83yHLXfIud3DPIJEKE9FwgStNgu+N1SMo=";
      };
    }
    .${system} or (throw "rebelle: ${system} is unsupported.");

  meta = {
    description = "Real media paint software for digital painting, with simulation of real-world color mixing, blending, wet-diffusion and drying.";
    homepage = "https://www.escapemotions.com/products/rebelle";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "rebelle";
    license = lib.licenses.unfree;
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    maintainers = with lib.maintainers; [
      imurx
    ];
  };

  passthru.updateScript = ./update.sh;
in
if stdenvNoCC.hostPlatform.isLinux then
  appimageTools.wrapType2 (finalAttrs: {
    inherit
      pname
      version
      src
      meta
      passthru
      ;

    extraInstallCommands = ''
      install -Dm 644 ${finalAttrs.contents}/com.escapemotions.rebelle.desktop -t $out/share/applications
      install -Dm 644 ${finalAttrs.contents}/com.escapemotions.rebelle.png -t $out/share/icons/hicolor/256x256/apps
      install -Dm 644 ${finalAttrs.contents}/usr/share/icons/hicolor/256x256/mimetypes/application-x-escapemotions-rebelle.png -t $out/share/icons/hicolor/256x256/mimetypes
      install -Dm 644 ${finalAttrs.contents}/usr/share/metainfo/com.escapemotions.rebelle.appdata.xml -t $out/share/metainfo
      install -Dm 644 ${finalAttrs.contents}/usr/share/mime/packages/com.escapemotions.rebelle.xml -t $out/share/mime/packages
      substituteInPlace $out/share/applications/com.escapemotions.rebelle.desktop \
        --replace-fail 'Exec=com.escapemotions.rebelle' 'Exec=rebelle'
      echo "GenericName=Digital Painting" >> $out/share/applications/com.escapemotions.rebelle.desktop
    '';
  })
else
  stdenvNoCC.mkDerivation (finalAttrs: {
    inherit
      pname
      version
      src
      passthru
      ;

    meta = meta // {
      mainDarwinApp = "${appname}.app";
    };

    nativeBuildInputs = [
      makeBinaryWrapper
      undmg
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{Applications,bin}
      cp -R '${appname}.app' $out/Applications/
      makeBinaryWrapper "$out/Applications/${appname}.app/Contents/MacOS/${appname}" "$out/bin/${finalAttrs.meta.mainProgram}"

      runHook postInstall
    '';

    # Avoid invalidating signature
    dontFixup = true;
  })
