{
  lib,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  capnproto,
  makeWrapper,
  nix-update-script,
  openssl,
  aws-lc,
  sqlite,
  gnupg,
  execline,
  gnused,
  installShellFiles,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sequoia-chameleon-gnupg";
  version = "0.13.2";

  src = fetchFromGitLab {
    owner = "sequoia-pgp";
    repo = "sequoia-chameleon-gnupg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+NZ6IVYcF+g65r883l5waTsuK1KeHJo4P66P3TTQ06s=";
  };

  cargoHash = "sha256-yoZExW2gulDFB6oc5rFizeYXXcVwrQbGlAgE2FdJlUA=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    pkg-config
    capnproto
    makeWrapper
    installShellFiles
  ];

  buildInputs = [
    openssl
    aws-lc
    sqlite
  ];

  # Disable Nettle in favor of OpenSSL's PQC support
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "crypto-openssl"
    "dane"
  ];

  env.ASSET_OUT_DIR = "target";

  postInstall = ''
    # Wrap to find gpg-agent from GnuPG.
    makeWrapper $out/bin/gpg-sq $out/bin/gpg \
      --suffix PATH : ${lib.makeBinPath [ gnupg ]}
    makeWrapper $out/bin/gpgv-sq $out/bin/gpgv \
      --suffix PATH : ${lib.makeBinPath [ gnupg ]}

    # Modify the output of gpgconf to resolve gpg to this package.
    substitute ${./gpgconf.el} $out/bin/gpgconf \
      --subst-var-by execlineb ${lib.getExe' execline "execlineb"} \
      --subst-var-by gpgconf ${lib.getExe' gnupg "gpgconf"} \
      --subst-var-by sed ${lib.getExe' gnused "sed"} \
      --subst-var out

    # Additional wrappers.
    chmod +x $out/bin/gpgconf
    ln -s gpg $out/bin/gpg2
    ln -s ${lib.getExe' gnupg "gpg"} $out/bin/gpg-g10code

    installManPage ${finalAttrs.env.ASSET_OUT_DIR}/man-pages/*.1
    installShellCompletion --cmd gpg-sq \
      --bash ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/gpg-sq.bash \
      --zsh ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/_gpg-sq \
      --fish ${finalAttrs.env.ASSET_OUT_DIR}/shell-completions/gpg-sq.fish
  '';

  # gpgconf: error creating socket directory
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Sequoia's reimplementation of the GnuPG interface";
    homepage = "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg";
    changelog = "https://gitlab.com/sequoia-pgp/sequoia-chameleon-gnupg/-/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      nickcao
      anish
    ];
    mainProgram = "gpg-sq";
  };
})
