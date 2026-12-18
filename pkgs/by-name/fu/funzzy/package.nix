{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "funzzy";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "cristianoliveira";
    repo = "funzzy";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ESsO3cfg3DcscmhlTMYK5h47QR10dmzIsBE8yb1FL5I=";
  };

  cargoHash = "sha256-yR3rItzINUKTZ//nttbxkQC24gmZVl2/nGkyPVs3Nqw=";

  checkFlags = [
    # timing-sensitive integration test, fails in the sandbox
    "--skip=service_signature_change_replaces_service_without_process_exit"
  ];

  # the integration tests need file system events, which the darwin sandbox does not deliver
  cargoTestFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--lib"
    "--bins"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Lightweight watcher";
    homepage = "https://github.com/cristianoliveira/funzzy";
    changelog = "https://github.com/cristianoliveira/funzzy/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kamadorueda ];
    mainProgram = "funzzy";
  };
})
