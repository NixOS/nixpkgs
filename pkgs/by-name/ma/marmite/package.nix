{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "marmite";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "rochacbruno";
    repo = "marmite";
    tag = finalAttrs.version;
    hash = "sha256-5oTwSsE5h5BmMh4Msx3qrre+vMLTxuZrTX42DsXuDr0=";
  };

  cargoHash = "sha256-/X3aGWL+YAJNeVyztl059RGUmfzlxO31HSOnG7SH/VU=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Static Site Generator for Blogs";
    homepage = "https://github.com/rochacbruno/marmite";
    changelog = "https://github.com/rochacbruno/marmite/releases/tag/${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ matthewcroughan ];
    mainProgram = "marmite";
  };
})
