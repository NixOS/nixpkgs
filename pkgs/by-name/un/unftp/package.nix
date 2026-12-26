{
  aws-lc,
  fetchFromGitHub,
  lib,
  libgit2,
  nix-update-script,
  pkg-config,
  versionCheckHook,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "unftp";
  version = "0.18.0";

  src = fetchFromGitHub {
    owner = "Cloudinvoke";
    repo = "unftp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-R0gX6OxZQAcp6m1w3JcGozyXWLgqXCbjGWq++rPmut0=";
  };

  cargoHash = "sha256-fbef3q1Q5AnqlXXJCGMyAxzuhh+KubuWqqhuCIIkgkg=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    libgit2
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "FTP(S) server with a couple of twists written in Rust";
    homepage = "https://unftp.rs/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ aiyion ];
    mainProgram = "unftp";
  };
})
