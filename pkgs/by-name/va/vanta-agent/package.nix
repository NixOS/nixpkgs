{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  versionCheckHook,
  writeShellApplication,
  common-updater-scripts,
  curl,
  jq,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "vanta-agent";
  version = "2.21.0";

  src = fetchurl {
    url = "https://agent-downloads.vanta.com/targets/versions/${finalAttrs.version}/vanta-amd64.deb";
    hash = "sha256-/9g+9ANR5wE0bkQOIL509oUKKm1LftE8OnBppGyAQdE=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [ dpkg ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share" "$out/bin"
    cp -r var/vanta "$out/share/"
    ln -s ../share/vanta/vanta-cli "$out/bin/vanta-cli"

    runHook postInstall
  '';

  # The agent verifies its binaries and updates them in a writable copy under /var/vanta.
  dontFixup = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-vanta-agent";
    runtimeInputs = [
      common-updater-scripts
      curl
      jq
    ];
    text = ''
      version=$(curl -fsSL https://agent-downloads.vanta.com/targets.json |
        jq -er '.signed.targets["versions/latest/vanta-amd64.deb"].custom.version')
      update-source-version vanta-agent "$version"
    '';
  });

  meta = {
    description = "Vanta Device Monitor compliance agent";
    longDescription = ''
      The package provides vanta-cli and the agent files in share/vanta.
      Running the service requires a writable copy in /var/vanta, enrollment
      configuration in /etc/vanta.conf and a compatible dynamic linker
      for the bundled osqueryd (e.g. programs.nix-ld on NixOS).
    '';
    homepage = "https://www.vanta.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = [ lib.maintainers.repparw ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "vanta-cli";
  };
})
