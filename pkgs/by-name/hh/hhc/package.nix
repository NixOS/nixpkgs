{
  lib,
  aws-lc,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hhc";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "inradii";
    repo = "hhc";
    tag = finalAttrs.version;
    hash = "sha256-ted56hXBCB8H5Plp3yr1/k/PnPYdv7lwor5M+QcTnpo=";
  };

  cargoHash = "sha256-aOk0n2VqiQObF7VOgBhA56lXpIa/tUaHWTYmXXO4xto=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to inspect and analyze HTTP response headers";
    homepage = "https://github.com/inradii/hhc";
    changelog = "https://github.com/inradii/hhc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "hhc";
  };
})
