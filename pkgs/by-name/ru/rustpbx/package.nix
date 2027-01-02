{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustpbx";
  version = "0.5.2";
  __structuredAttrs = true;

  # Upstream test suite is timing- and network-dependent
  doCheck = false;

  src = fetchFromGitHub {
    owner = "restsend";
    repo = "rustpbx";
    hash = "sha256-hKlCb/7kmvif9zyufdhftLlnEt012Tfk+hN/T8Nke5s=";
    tag = "${finalAttrs.version}";
  };

  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    cp ${./Cargo.lock} Cargo.lock
  '';

  buildInputs = [ sqlite ];

  preBuild = "unset AWS_LC_SYS_USE_SYSTEM;";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A high-performance, software-defined PBX built in Rust.";
    homepage = "https://github.com/restsend/rustpbx";
    changelog = "https://github.com/restsend/rustpbx/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ paepcke ];
    mainProgram = "rustpbx";
  };
})
