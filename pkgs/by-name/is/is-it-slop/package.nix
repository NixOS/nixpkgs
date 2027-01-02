{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  versionCheckHook,
}:

rustPlatform.buildRustPackage {
  pname = "is-it-slop";
  version = "0-unstable-2026-11-21";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sermuns";
    repo = "is-it-slop";
    rev = "c486907b6ceaa6140ec8386b12eeb72d87849323";
    hash = "sha256-4Srni7uHbyACh2Z3jpunbE+YfGfILvNCdx6ieYziP4A=";
  };

  cargoHash = "sha256-AJrhqRUwL7K8n5VxtFWBF9kSZZK/dyCxyqHm9iFkR8c=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  doInstallCheck = false;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "CLI for detecting signs of LLM-generated code in Rust projects";
    homepage = "https://github.com/sermuns/is-it-slop";
    license = lib.licenses.wtfpl;
    maintainers = with lib.maintainers; [ yvnth ];
    mainProgram = "is-it-slop";
  };
}
