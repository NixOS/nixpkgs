{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  zlib,
  postgresql,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yamlbase";
  version = "0.8.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rvben";
    repo = "yamlbase";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ob7z6ICrzbd0qpBMym7aypS1Ei8kGK+1FVqCPogV0SA=";
  };

  cargoHash = "sha256-X2KVe+wpIFhAiRvaV0Aisr+XyFLQQ5Gyd0WrvGVkXtI=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
    zlib
  ];

  nativeCheckInputs = [
    # In a couple of tests runs `psql` as a child process and does network IO
    postgresql
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight SQL server that serves YAML-defined tables over standard SQL protocols";
    homepage = "https://github.com/rvben/yamlbase";
    changelog = "https://github.com/rvben/yamlbase/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "yamlbase";
  };
})
