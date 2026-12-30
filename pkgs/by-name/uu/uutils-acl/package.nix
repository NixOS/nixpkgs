{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "uutils-acl";
  version = "0.0.1-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "uutils";
    repo = "acl";
    rev = "a0210dbd95b1ac357e38cfa5927252ecbe5273c0";
    hash = "sha256-MAPOZdKHiQdbHcpV7uVDZNHIK5rTdZvllKQjntcFyrY=";
  };

  cargoHash = "sha256-PxsVjkg+Oo+KHGrvuNwW61hbPsqnypdA05cfl96Ra14=";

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
