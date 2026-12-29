{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rubash";
  version = "1.5.9";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "unixwin";
    repo = "rubash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VRo+wWK39HCEjnjlPeTwUQx5/k91FgOOP8m53qyiKZM=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-9MOp93T1CW1i7a3CArz0LwzhwhLXgodg16VahPJWVzw=";

  doCheck = false; # Tests are running too slow.

  passthru = {
    shellPath = "/bin/rubash";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Rust GNU Bash compatible shell engine with no POSIX emulation layer";
    homepage = "https://github.com/unixwin/rubash";
    changelog = "https://github.com/unixwin/rubash/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eveeifyeve ];
    mainProgram = "rubash";
  };
})
