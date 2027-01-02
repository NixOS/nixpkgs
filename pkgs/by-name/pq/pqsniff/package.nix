{
  lib,
  fetchFromGitHub,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pqsniff";
  version = "0.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "xydac";
    repo = "pqsniff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ug2zhLE+ePatzZWE0yyAgZuFoymwxDBYPX5yt7glafM=";
  };

  cargoHash = "sha256-hbJFq0QBBmdPtkC70JdGNfcAmNO26NSwg7rpk9ebrDk=";

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to check if TLS and QUIC connections use post-quantum key exchange";
    homepage = "https://github.com/xydac/pqsniff";
    changelog = "https://github.com/xydac/pqsniff/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "pqsniff";
  };
})
