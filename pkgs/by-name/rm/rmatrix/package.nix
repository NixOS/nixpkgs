{
  rustPlatform,
  fetchFromGitHub,
  lib,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rmatrix";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Tripstack-Corp";
    repo = "rmatrix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DcnCCBiOAxhqvcaa/oG8+nDECT9Z8lJ79QAYA3nXcbk=";
  };

  cargoHash = "sha256-JtFNmvqgKyyQY1UfgBB0r36kVuOROr9Gmmdk0pxgyFA=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Digital rain for modern terminals";
    maintainers = with lib.maintainers; [ yarn ];
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
    homepage = "https://github.com/Tripstack-Corp/rmatrix";
    mainProgram = "rmatrix";
  };
})
