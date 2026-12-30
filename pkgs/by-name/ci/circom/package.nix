{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "circom";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "iden3";
    repo = "circom";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ANYz4hmFvW56O6ZxKAU7GQ2Bsm1jRlikupj0MDYgvsM=";
  };

  cargoHash = "sha256-NbSrz+NL1HriEAXFy7D7GiB2tqvd11rMpGeijcD1SHI=";
  doCheck = false;

  meta = {
    description = "zkSnark circuit compiler";
    mainProgram = "circom";
    homepage = "https://github.com/iden3/circom";
    changelog = "https://github.com/iden3/circom/blob/${finalAttrs.src.rev}/RELEASES.md";
    license = lib.licenses.gpl3Only;
    maintainers = [ ];
  };
})
