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
  version = "3.40.0";

  src = fetchFromGitHub {
    owner = "chenxiaolong";
    repo = "avbroot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zxyyEsCUNfHq9ylIepA6u3zx7U/yvLgC0BzkH+fCOT8=";
  };

  cargoHash = "sha256-B1tqXoHgp7qarTqNUOLcmF8hBDV9uJvrSxoLxdPxVow=";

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
