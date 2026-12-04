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
  pname = "hvt";
  version = "0.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "affolter-engineering";
    repo = "hvt";
    tag = finalAttrs.version;
    hash = "sha256-YXF7wEir2ofmzvPvshOE0lVqJ24WCFOTyE71CDgB9MU=";
  };

  cargoHash = "sha256-1MWL27NqsAH1GhetRhg4n6mIufbMyXTCFOzpmdszWOw=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to do HTTP Verb Tampering";
    homepage = "https://github.com/affolter-engineering/hvt";
    changelog = "https://github.com/affolter-engineering/hvt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "hvt";
  };
})
