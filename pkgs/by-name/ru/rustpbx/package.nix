{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustpbx";
  version = "0.5.2-rc";
  __structuredAttrs = true;

  # Upstream test suite is timing- and network-dependent and fails in the
  # sandbox; we only need the build and the binary itself to work.
  doCheck = false;

  src = fetchFromGitHub {
    owner = "restsend";
    repo = "rustpbx";
    rev = "d29013bf1b4020bdf320bd90aa00157b80ebbcbe";
    hash = "sha256-QBXSgjAddv2SfOdxBD/PEpCbnMUEg+bUT6YTgZiOwHA=";
  };

  # Upstream does not commit Cargo.lock.
  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    cp ${./Cargo.lock} Cargo.lock
  '';

  buildInputs = [ sqlite ];

  preBuild = "unset AWS_LC_SYS_USE_SYSTEM;";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A PBX written by rust";
    homepage = "https://github.com/restsend/rustpbx";
    changelog = "https://github.com/restsend/rustpbx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ paepcke ];
    mainProgram = "rustpbx";
  };
})
