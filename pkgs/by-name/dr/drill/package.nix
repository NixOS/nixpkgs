{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "drill";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "fcsonline";
    repo = "drill";
    tag = finalAttrs.version;
    hash = "sha256-YnInBTqqzbZmFpuw7oyowl9/4BsxFo+/Wd3dVmuPw7A=";
  };

  cargoHash = "sha256-Wxn1A5i1rDQXc8+yxfE7nO3cCT/Re/IGW8UQFsFvbEg=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    pkg-config
  ];

  env = {
    OPENSSL_LIB_DIR = "${lib.getLib openssl}/lib";
    OPENSSL_DIR = "${lib.getDev openssl}";
  };

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    openssl
  ];

  checkFlags = [
    # reqwest: No CA certificates were loaded from the system (sandbox)
    "--skip=actions::request::tests::large_body_without_assign_is_drained_not_retained"
    "--skip=actions::request::tests::measures_full_body_transfer_time"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "HTTP load testing application inspired by Ansible syntax";
    homepage = "https://github.com/fcsonline/drill";
    changelog = "https://github.com/fcsonline/drill/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "drill";
  };
})
