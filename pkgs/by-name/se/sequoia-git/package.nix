{
  lib,
  aws-lc,
  libgit2,
  rustPlatform,
  fetchFromGitLab,
  fetchpatch,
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

  cargoHash = "sha256-zLfNMdSzvwkp1eCoNUjb5qWvwmLqOBjo3Kk6xtcWvBg=";

  cargoPatches = [
    # Add a Cargo feature for the OpenSSL backend
    # https://gitlab.com/sequoia-pgp/sequoia-git/-/merge_requests/126
    (fetchpatch {
      url = "https://gitlab.com/sequoia-pgp/sequoia-git/-/commit/560f67e72c0a38f9b48f197e40cabd498a984274.patch";
      hash = "sha256-YwqC0554nYS3MBslky79rpd5ii7sich1A/HrDOIjixE=";
    })
  ];

  buildInputs = [
    aws-lc
    libgit2
    openssl.dev
    sqlite.dev
  ];

  # Disable Nettle in favor of OpenSSL's PQC support
  buildNoDefaultFeatures = true;
  buildFeatures = [ "crypto-openssl" ];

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
