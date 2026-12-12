{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-acl";
  version = "0.0.1-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "acl";
    rev = "9c6b2707a4ba24f22f302cb365383680d804ade8";
    hash = "sha256-D4yLxBdVxxCOnlgrJQVDowpLhkX/Zt4plPT0Q4mE0RA=";
  };

  cargoHash = "sha256-UE2ua0lSmasZ7jlugRa9JPDct/XHOh7yy5HQXePRwiU=";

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
