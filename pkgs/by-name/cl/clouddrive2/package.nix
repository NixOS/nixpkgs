{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  versionCheckHook,
}:
let
  os = if stdenv.hostPlatform.isDarwin then "macos" else "linux";
  arch = if stdenv.hostPlatform.isAarch64 then "aarch64" else "x86_64";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "clouddrive2";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.1";
=======
<<<<<<< HEAD
  version = "1.2.1";
=======
  version = "1.2.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.3";
=======
  version = "1.2.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchurl {
    url = "https://github.com/cloud-fs/cloud-fs.github.io/releases/download/v${finalAttrs.version}/clouddrive-2-${os}-${arch}-${finalAttrs.version}.tgz";
    hash =
      {
<<<<<<< HEAD
<<<<<<< HEAD
        x86_64-linux = "sha256-SCjQMgpn9+Xzfca++bT2Z2z5ZUC7yz8XQcjrZn46L08=";
        aarch64-linux = "sha256-CgVEZB0EJlgS0sznX7W97LdtiiOuwM3eyxV5z19eBWA=";
        aarch64-darwin = "sha256-m50JpiPPXh9lc198gd7BHotDCNoa9xO5jLT9hMt0lB4=";
=======
<<<<<<< HEAD
        x86_64-linux = "sha256-SCjQMgpn9+Xzfca++bT2Z2z5ZUC7yz8XQcjrZn46L08=";
        aarch64-linux = "sha256-CgVEZB0EJlgS0sznX7W97LdtiiOuwM3eyxV5z19eBWA=";
        aarch64-darwin = "sha256-m50JpiPPXh9lc198gd7BHotDCNoa9xO5jLT9hMt0lB4=";
=======
        x86_64-linux = "sha256-ZYitrGaxbLqJuDkkN455TFv6LNR1/4bCY8y88FQOQ78=";
        aarch64-linux = "sha256-P3ZD8+j5ECDn7Zp3KbFs90AiDVhg3r5GHYIFB/49yIQ=";
        aarch64-darwin = "sha256-NGb4I3hkrJrsBhrnZSrGkgJikyUaf0fiLUVLEmhizE4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        x86_64-linux = "sha256-ZYitrGaxbLqJuDkkN455TFv6LNR1/4bCY8y88FQOQ78=";
        aarch64-linux = "sha256-P3ZD8+j5ECDn7Zp3KbFs90AiDVhg3r5GHYIFB/49yIQ=";
        aarch64-darwin = "sha256-NGb4I3hkrJrsBhrnZSrGkgJikyUaf0fiLUVLEmhizE4=";
=======
        x86_64-linux = "sha256-SCjQMgpn9+Xzfca++bT2Z2z5ZUC7yz8XQcjrZn46L08=";
        aarch64-linux = "sha256-CgVEZB0EJlgS0sznX7W97LdtiiOuwM3eyxV5z19eBWA=";
        aarch64-darwin = "sha256-m50JpiPPXh9lc198gd7BHotDCNoa9xO5jLT9hMt0lB4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      }
      .${stdenv.hostPlatform.system} or (throw "unsupported system ${stdenv.hostPlatform.system}");
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/opt/clouddrive2
    cp -r wwwroot "$out/opt/clouddrive2/wwwroot"
    cp -r clouddrive "$out/opt/clouddrive2/clouddrive"
    makeWrapper $out/opt/clouddrive2/clouddrive $out/bin/clouddrive

    runHook postInstall
  '';

  nativeInstallCheckPhaseInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    homepage = "https://www.clouddrive2.com";
    changelog = "https://github.com/cloud-fs/cloud-fs.github.io/releases/tag/v${finalAttrs.version}";
    description = "Multi-cloud drives management tool supporting mounting cloud drives locally";
    longDescription = ''
      CloudDrive is a powerful multi-cloud drive management tool that provides a multi-cloud
      drive solution that includes local mounting of cloud drives. It supports lots of cloud
      drives in China.
    '';
    mainProgram = "clouddrive";
    license = lib.licenses.unfree;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ ltrump ];
  };
})
