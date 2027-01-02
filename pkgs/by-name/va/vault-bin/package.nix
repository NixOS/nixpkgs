{
  lib,
  stdenv,
  fetchzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vault-bin";
  version = "2.2.3";

  strictDeps = true;
  __structuredAttrs = true;

  src =
    let
      inherit (stdenv.hostPlatform) system;
      selectSystem = attrs: attrs.${system} or (throw "Unsupported system: ${system}");
      suffix = selectSystem {
        x86_64-linux = "linux_amd64";
        aarch64-linux = "linux_arm64";
        i686-linux = "linux_386";
        aarch64-darwin = "darwin_arm64";
      };
      hash = selectSystem {
        x86_64-linux = "sha256-MmkZx9UctAgVJTzYx9JewP9BzSx6HzJScV6mdKXUvGQ=";
        aarch64-linux = "sha256-porHUMDUlzG5eojf+ab63JEyxN1H2du9IKnK2X//RAg=";
        i686-linux = "sha256-H15d68dg4Ifr2Rdx2w4+9qhj5Kthed8ehmjB/yTDrbY=";
        aarch64-darwin = "sha256-KpfnHBkkxIaSq62itrqAVbn7jj5JG9hDEHEfGMV1OgQ=";
      };
    in
    fetchzip {
      url = "https://releases.hashicorp.com/vault/${finalAttrs.version}/vault_${finalAttrs.version}_${suffix}.zip";
      stripRoot = false;
      inherit hash;
    };

  dontConfigure = true;
  dontBuild = true;
  dontStrip = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall
    install -D vault $out/bin/vault
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/vault --help
    $out/bin/vault version
    runHook postInstallCheck
  '';

  dontPatchELF = true;
  dontPatchShebangs = true;

  passthru.updateScript = ./update-bin.sh;

  meta = {
    description = "Tool for managing secrets, this binary includes the UI";
    homepage = "https://www.vaultproject.io";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.bsl11;
    maintainers = with lib.maintainers; [
      psyanticy
      Chili-Man
      techknowlogick
    ];
    mainProgram = "vault";
    platforms = [
      "x86_64-linux"
      "i686-linux"
      "aarch64-darwin"
      "aarch64-linux"
    ];
  };
})
