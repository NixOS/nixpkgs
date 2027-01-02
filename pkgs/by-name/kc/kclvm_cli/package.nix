{
  lib,
  rustPlatform,
  fetchFromGitHub,
  kclvm,
  rustc,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kclvm_cli";
  version = "0.11.2";

  src = fetchFromGitHub {
    owner = "kcl-lang";
    repo = "kcl";
    rev = "v${finalAttrs.version}";
    hash = "sha256-6XDLxTpgENhP7F51kicAJB7BNMtX4cONKJApAhqgdno=";
  };

  sourceRoot = "${finalAttrs.src.name}/cli";

  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    ln -s ${finalAttrs.cargoDeps.lockFile} Cargo.lock
  '';

  buildInputs = [
    kclvm
    rustc
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--generate-lockfile" ]; };

  meta = {
    description = "High-performance implementation of KCL written in Rust that uses LLVM as the compiler backend";
    homepage = "https://github.com/kcl-lang/kcl";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      selfuryon
    ];
    mainProgram = "kclvm_cli";
  };
})
