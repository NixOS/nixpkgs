{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-acl";
  version = "0.0.1-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "acl";
    rev = "e5ae2fa3c6188f83ad2cae75f3a2aafba40c6d4a";
    hash = "sha256-qCSpKwlYv0vJIaSWRhZu3Z9mwacQL98JvS2od1oALLw=";
  };

  cargoHash = "sha256-ggslBbO6pW/lhX2AtF1LYd7dZuob87Az2KwligItxPQ=";

  cargoBuildFlags = [ "--workspace" ];

  checkFlags = [
    # Operation not supported
    "--skip=common::util::tests::test_compare_xattrs"
    # assertion failed
    "--skip=test_setfacl::test_invalid_arg"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Rust reimplementation of the acl project";
    homepage = "https://github.com/uutils/acl";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kyehn ];
    platforms = lib.platforms.unix;
  };
})
