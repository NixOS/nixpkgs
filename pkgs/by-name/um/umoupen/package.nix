{
  lib,
  appimageTools,
  stdenvNoCC,
  fetchurl,

  makeBinaryWrapper,
  unzip,
}:

let
  pname = "umoupen";
  appname = "Umoupen";
  version = "0.9.65";

  inherit (stdenvNoCC.hostPlatform) system;

  src =
    {
      x86_64-linux = fetchurl {
        url = "https://github.com/umousoft/umoupen-releases/releases/download/v${version}/Umoupen-x86_64.AppImage";
        hash = "sha256-jPMZqkhmhAFBjttUqtZg4CFHq2/44UNgOxgGHd/hTSM=";
      };
      aarch64-darwin = fetchurl {
        url = "https://github.com/umousoft/umoupen-releases/releases/download/v${version}/Umoupen-mac-arm.zip";
        hash = "sha256-pP1MegYYOUXdXtXKp3Oz33nfZFptVkOD1eIc8M4AmJQ=";
      };
    }
    .${system} or (throw "umoupen: ${system} is unsupported.");

  meta = {
    description = "Animation and drawing software for artists";
    homepage = "https://umoupen.app/";
    changelog = "https://github.com/umousoft/umoupen-releases/releases/tag/v${version}";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "umoupen";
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
      install -Dm 644 ${finalAttrs.contents}/umoupen.desktop -t $out/share/applications
      install -Dm 644 ${finalAttrs.contents}/umoupen.png -t $out/share/icons/hicolor/512x512/apps
      substituteInPlace $out/share/applications/umoupen.desktop \
        --replace-fail 'Exec=Umoupen' 'Exec=umoupen'
    '';

    extraPkgs = pkgs: [
      pkgs.ffmpeg
    ];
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
      unzip
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{Applications,bin}
      cp -R '${appname}.app' $out/Applications/
      makeBinaryWrapper "$out/Applications/${appname}.app/Contents/MacOS/main" "$out/bin/${finalAttrs.meta.mainProgram}"

      runHook postInstall
    '';

    # Avoid invalidating signature
    dontFixup = true;
  })
