{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  protobuf,
  bzip2,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "avbroot";
  version = "3.41.1";

  src = fetchFromGitHub {
    owner = "chenxiaolong";
    repo = "avbroot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8TcayAKmmHDreQHELibELA7aXL5Txb4ehQk3JUvkfQQ=";
  };

  cargoHash = "sha256-Mnm238uyo3I/nzPgUghO7Y3aovopjBnZ/jlPKJ/jhu8=";

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [ bzip2 ];

  meta = {
    description = "Sign (and root) Android A/B OTAs with custom keys while preserving Android Verified Boot";
    homepage = "https://github.com/chenxiaolong/avbroot";
    changelog = "https://github.com/chenxiaolong/avbroot/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ oluceps ];
    mainProgram = "avbroot";
  };
})
