{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  openssl,
  perl,
  pkg-config,
  python3,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "prpl";
  version = "1.0.0-alpha.8.9";

  src = fetchFromGitHub {
    owner = "thecharge";
    repo = "prpl-lang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-21dawMvfc4YWqXLLno6/or8lN3qu/f4DsVKYHL/HtvI=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  buildAndTestSubdir = "crates/prpl-cli";

  nativeBuildInputs = [
    cmake
    perl
    pkg-config
    python3
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    openssl
  ];

  dontUseCmakeConfigure = true;

  # Workspace integration tests require external toolchain dependencies (e.g. zig).
  doCheck = false;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  meta = {
    description = "Typed systems language toolchain co-designed for humans and AI coding agents";
    homepage = "https://prpl.sndv.xyz";
    changelog = "https://github.com/thecharge/prpl-lang/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "prpl";
    platforms = lib.platforms.unix;
  };
})
