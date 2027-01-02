{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

let
  version = "3.39.17";
  sources = {
    i686-linux = fetchurl {
      url = "https://bin.ngrok.com/a/3273uezqTRt/ngrok-v3-3.39.17-linux-386";
      hash = "sha256-KbhAtBdUSxc054G4F6v2saTXmaCbB8xMpoadkezsy6A=";
    };
    x86_64-linux = fetchurl {
      url = "https://bin.ngrok.com/a/41yXKsce9Qo/ngrok-v3-3.39.17-linux-amd64";
      hash = "sha256-t6/uPi70u0u7jF7lDjLpqKIlve6BdPmnju3PrNCxn+M=";
    };
    aarch64-linux = fetchurl {
      url = "https://bin.ngrok.com/a/m82YtWYLfJU/ngrok-v3-3.39.17-linux-arm64";
      hash = "sha256-sIMJIvpQtl9TdYdGjILSEVx4Zrherpz1Hl0n21ar8Jc=";
    };
    aarch64-darwin = fetchurl {
      url = "https://bin.ngrok.com/a/8VMrE63Z9Ua/ngrok-v3-3.39.17-darwin-arm64";
      hash = "sha256-YgkHIPAWfWA5GFRiFfUO4vu2q1X4ND7z1xlU35te+zY=";
    };
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ngrok";
  inherit version;

  src = sources.${stdenv.hostPlatform.system};

  sourceRoot = ".";

  unpackPhase = ''
    runHook preUnpack
    cp $src ngrok
    runHook postUnpack
  '';

  buildPhase = ''
    runHook preBuild
    chmod a+x ngrok
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -D ngrok $out/bin/ngrok
    runHook postInstall
  '';

  passthru = {
    platforms = builtins.attrNames sources;
    inherit sources;
    updateScript = ./update.sh;
    tests.version = testers.testVersion { package = finalAttrs.finalPackage; };
  };

  # Stripping causes SEGFAULT on darwin
  dontStrip = stdenv.hostPlatform.isDarwin;

  meta = {
    description = "Allows you to expose a web server running on your local machine to the internet";
    homepage = "https://ngrok.com/";
    downloadPage = "https://ngrok.com/download";
    changelog = "https://ngrok.com/docs/agent/changelog/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    platforms = builtins.attrNames sources;
    maintainers = with lib.maintainers; [
      bobvanderlinden
      brodes
    ];
    mainProgram = "ngrok";
  };
})
