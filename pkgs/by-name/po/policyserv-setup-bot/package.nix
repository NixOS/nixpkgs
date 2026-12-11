{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  matrix-sdk-crypto-nodejs,
  nodejs,
  tsx,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "policyserv-setup-bot";
  version = "0.0.8";

  src = fetchFromGitHub {
    owner = "matrix-org";
    repo = "policyserv-setup-bot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OmQGFRdek+BahfFf9kM5GAIju+dlJOAF0L/oxeZb3Z4=";
  };

  npmDepsHash = "sha256-CbcIALIGrDb50Onw7y7+6ne87KzKsvdY0ECEp9ZPDH8=";

  dontNpmBuild = true;

  postInstall = ''
    cryptoPath="$out/lib/node_modules/policyserv-setup-bot/node_modules/@matrix-org/matrix-sdk-crypto-nodejs"
    rm -rf "$cryptoPath"
    ln -s ${matrix-sdk-crypto-nodejs}/lib/node_modules/@matrix-org/matrix-sdk-crypto-nodejs \
      "$cryptoPath"

    makeWrapper ${lib.getExe nodejs} $out/bin/policyserv-setup-bot \
      --add-flags "${lib.getExe tsx}" \
      --add-flags "$out/lib/node_modules/policyserv-setup-bot/src/index.ts"
  '';

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    description = "Matrix bot to set up communities with policyserv";
    homepage = "https://github.com/matrix-org/policyserv-setup-bot";
    changelog = "https://github.com/matrix-org/policyserv-setup-bot/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hexa ];
    mainProgram = "policyserv-setup-bot";
  };
})
