{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "apt-everywhere";
  version = "0.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Ducthinh2014123";
    repo = "apt-everywhere";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wiI+sKYaKUeyQGGhT/LphYrqodlfccl1J9MWPgRyqMk=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  postUnpack = ''
    cp ${./Cargo.lock} $sourceRoot/Cargo.lock
  '';

  meta = {
    description = "Use apt commands across Linux, macOS, Windows, and Termux package managers";
    homepage = "https://github.com/Ducthinh2014123/apt-everywhere";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ducthinh2005 ];
    mainProgram = "apt-everywhere";
  };
})
