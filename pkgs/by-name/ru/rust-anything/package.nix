{
  lib,
  rustPlatform,
  fetchFromGitHub,
  perl,
  procps,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rust-anything";
  version = "6.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "erkamyaman";
    repo = "rust-anything";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8RC/JmOG0Fk9hpf1OF68hjAUBbv1wro4xsjRMx2eZT8=";
  };

  cargoHash = "sha256-HVsC/bFrRkkVKWUl9RIOo66qs0rgvtBwsyHQ2klz060=";

  # some tests bind and connect to localhost sockets
  __darwinAllowLocalNetworking = true;

  # the integration tests in tests/ use external toolchains (node, go, etc.),
  # so only the unit tests are run
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  # a few unit tests spawn ps, kill and perl
  nativeCheckInputs = [
    perl
    procps
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Migrate an app to Rust piece by piece, checked against the original's recorded behavior";
    homepage = "https://rustanything.ai";
    changelog = "https://github.com/erkamyaman/rust-anything/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "rust-anything";
    maintainers = with lib.maintainers; [ monda72 ];
  };
})
