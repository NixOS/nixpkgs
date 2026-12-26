{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

let
  version = "3.39.16";
  sources = {
    i686-linux = fetchurl {
      url = "https://bin.ngrok.com/a/9QToFkEVvJg/ngrok-v3-3.39.16-linux-386";
      hash = "sha256-SFjCRwEe+gL/mWjFOGVYUz40vab73Lryckxw56n4v/A=";
    };
    x86_64-linux = fetchurl {
      url = "https://bin.ngrok.com/a/gaP43KdLZP5/ngrok-v3-3.39.16-linux-amd64";
      hash = "sha256-KmQbrx9EP5IllJEghLkVNFQ1b08s0zUfBk/+zkJc+xk=";
    };
    aarch64-linux = fetchurl {
      url = "https://bin.ngrok.com/a/9HcLRRQMyUo/ngrok-v3-3.39.16-linux-arm64";
      hash = "sha256-XpQrrezX7u9NVzPRZWC+0c+pmS0R6wjjtFxevhCXBYI=";
    };
    aarch64-darwin = fetchurl {
      url = "https://bin.ngrok.com/a/cjpU8LZtPBp/ngrok-v3-3.39.16-darwin-arm64";
      hash = "sha256-R+uMz2X/b1cAPz3LW2PeTn3MfIQbZX0bFGRHXH1bhEM=";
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
