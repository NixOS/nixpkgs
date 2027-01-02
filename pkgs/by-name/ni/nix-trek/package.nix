{
  lib,
  rustPlatform,
  fetchFromGitHub,
  git,
  ps,
  pkg-config,
  sqlite,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-trek";
  version = "0.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fernando-villalba";
    repo = "nix-trek";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7HePEP3oLN9OxyNc04p2lV3uE9kzqNsErWkjfooaItA=";
  };

  cargoHash = "sha256-Ngzx5AyIcfYadY5cVC5FyzyqC7z3NiFJ+E3jKTSFscE=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ sqlite ];

  nativeCheckInputs = [
    git
    ps
    writableTmpDirAsHomeHook
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal UI and CLI showing what is in a Nix store, why it is there, and what changed";
    homepage = "https://github.com/fernando-villalba/nix-trek";
    changelog = "https://github.com/fernando-villalba/nix-trek/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fernando-villalba ];
    mainProgram = "nix-trek";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
