{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nixosTests,
  nodejs,
}:

buildNpmPackage (finalAttrs: {
  pname = "pairdrop";
  version = "1.11.3";

  src = fetchFromGitHub {
    owner = "schlagmichdoch";
    repo = "PairDrop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-U8Bc1rTw7sBZvnvfUhDr60ZmfdBiDQhhzrTTZo6XLqU=";
  };

  inherit nodejs;
  npmDepsHash = "sha256-3tjTU0MqxC0wMHoavbOckoF432LSvMhQI92oXszfu0Y=";

  dontNpmBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec/pairdrop
    cp -r * $out/libexec/pairdrop

    # https://github.com/schlagmichdoch/PairDrop/blob/v1.10.10/.dockerignore
    rm -rf $out/libexec/pairdrop/{.github,dev,docs,licenses,pairdrop-cli,*.md,*.yml,Dockerfile,rtc_config_example.json,turnserver_example.conf}

    makeWrapper ${nodejs}/bin/node "$out/bin/pairdrop" \
      --add-flags "server/index.js" \
      --chdir "$out/libexec/pairdrop"

    runHook postInstall
  '';

  passthru = {
    tests = {
      inherit (nixosTests) pairdrop;
    };
  };

  meta = {
    changelog = "https://github.com/schlagmichdoch/PairDrop/releases/tag/${finalAttrs.src.tag}";
    description = "Local file sharing in your browser";
    mainProgram = "pairdrop";
    longDescription = ''
      PairDrop is a sublime alternative to AirDrop that works on all platforms.
      Send images, documents or text via peer to peer connection to devices in the same local network/Wi-Fi or to paired devices.
    '';
    homepage = "https://github.com/schlagmichdoch/PairDrop";
    knownVulnerabilities = [
      "Upstream project is not very active and has not addressed reported and published security vulnerabilities"
      "CVE-2026-108555: IP Spoofing via cf-connecting-ip Header"
      "CVE-2026-142300: Prototype Pollution via __proto__ Public Room ID"
      "CVE-2026-142304: Pairing Key Brute Force via Per-Connection Rate Limiting"
      "Other vulnerabilities reported on the project's issue tracker"
    ];
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      diogotcorreia
    ];
  };
})
