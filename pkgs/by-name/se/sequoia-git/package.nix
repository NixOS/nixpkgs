{
  lib,
  aws-lc,
  libgit2,
  rustPlatform,
  fetchFromGitLab,
  openssl,
  sqlite,
  pkg-config,
  installShellFiles,
  nix-update-script,
  versionCheckHook,
  cacert,
  gnupg,
  gitMinimal,
  libfaketime,
  ...
}:
rustPlatform.buildRustPackage (final: {
  pname = "sequoia-git";
  version = "0.6.1";

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-git";
    tag = "v${final.version}";
    hash = "sha256-5NLzT0l/yCYcOIcI9Eu3CFgSzGriTzwqxFCGoRIRvlE=";
  };

  cargoHash = "sha256-tINrQwhwfvitTaZg9BQY83ZyKWn05nHxnQdVZlSl3gY=";

  # no backend features upstream, use OpenSSL for PQC support
  cargoPatches = [ ./openssl-backend.patch ];

  buildInputs = [
    aws-lc
    libgit2
    openssl.dev
    sqlite.dev
  ];

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    installShellFiles
  ];

  nativeCheckInputs = [
    cacert
    gnupg
    gitMinimal
    libfaketime
  ];

  env.ASSET_OUT_DIR = "target";

  postInstall = ''
    installManPage ${final.env.ASSET_OUT_DIR}/man-pages/*.1
    installShellCompletion --bash ${final.env.ASSET_OUT_DIR}/shell-completions/${final.meta.mainProgram}.bash
    installShellCompletion --zsh ${final.env.ASSET_OUT_DIR}/shell-completions/_${final.meta.mainProgram}
    installShellCompletion --fish ${final.env.ASSET_OUT_DIR}/shell-completions/${final.meta.mainProgram}.fish
  '';

  __structuredAttrs = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://sequoia-pgp.gitlab.io/sequoia-git";
    license = lib.licenses.lgpl2Plus;
    maintainers = [ lib.maintainers.matthiasbeyer ];
    mainProgram = "sq-git";
  };
})
