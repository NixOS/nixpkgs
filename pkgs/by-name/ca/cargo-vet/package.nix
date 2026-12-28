{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-vet";
  version = "0.10.5";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "cargo-vet";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b2wVoaxP2yP+QJX42WM7rgfkNCIfG+GGCTtjG8FhQ9c=";
  };

  cargoHash = "sha256-z/7EhCnyuhZfVhJZPBa4EDKKe0o7RppNTWYRYrp4z1o=";

  # the test_project tests require internet access
  checkFlags = [ "--skip=test_project" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to help projects ensure that third-party Rust dependencies have been audited by a trusted source";
    changelog = "https://github.com/mozilla/cargo-vet/releases/tag/v${finalAttrs.version}";
    mainProgram = "cargo-vet";
    homepage = "https://mozilla.github.io/cargo-vet";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      jk
      matthiasbeyer
      ilkecan
    ];
  };
})
