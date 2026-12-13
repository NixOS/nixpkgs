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
  pname = "xssearch";
  version = "0.2.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "affolter-engineering";
    repo = "xssearch";
    tag = finalAttrs.version;
    hash = "sha256-6chZYGDA52jfX2ppjx7Zgoe/HETEwddrWQCtPU+BM4w=";
  };

  cargoHash = "sha256-x7itvl6WLY2ePDMLHSS0ySW9zcSyy68UwRCHBrEDCPM=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Advanced XSS detection tool";
    homepage = "https://github.com/affolter-engineering/xssearch";
    changelog = "https://github.com/affolter-engineering/xssearch/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "xssearch";
  };
})
