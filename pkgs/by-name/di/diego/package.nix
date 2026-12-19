{
  lib,
  aws-lc,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "diego";
  version = "0.25.0";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "kent-tokyo";
    repo = "diego";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nY1HOygfr/ZKwI6TN08q9G7AkZTuBShnRWg4HlWa7d4=";
  };

  cargoHash = "sha256-CmLFW/13HBGFQYGREqeYiGBTYWlrL9Yfug8Im/cz2R4=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Active Directory security diagnostics";
    homepage = "https://github.com/kent-tokyo/diego";
    changelog = "https://github.com/kent-tokyo/diego/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "diego";
  };
})
