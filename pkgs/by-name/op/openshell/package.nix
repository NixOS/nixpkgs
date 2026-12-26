{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  cacert,
  gitMinimal,
  nix-update-script,
  openssh,
  pkg-config,
  sqlite,
  z3,
}:

let
  # Z3 5.5.0's theory_nseq solver returns `unknown` (`incomplete (theory nseq)`)
  # on satisfiable path-containment queries in openshell-prover (for example
  # `endpoint_selector_single_star_crosses_path_separators`), whereas 5.4.1
  # solves them as `sat`. Pin Z3 to 5.4.1 for openshell until upstream Z3
  # fixes the regression (see https://github.com/Z3Prover/z3/issues/12280).
  z3_5_4_1 = z3.overrideAttrs (finalAttrs: {
    version = "5.4.1";
    src = fetchFromGitHub {
      owner = "Z3Prover";
      repo = "z3";
      rev = "z3-${finalAttrs.version}";
      hash = "sha256-wac7ZB8HOFxcw5fdOfWu8wiMHFQ/z+dLMJE4Q32xbsI=";
    };
  });
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openshell";
  version = "0.1.14";

  src = fetchFromGitHub {
    owner = "ai-openshell";
    repo = "openshell";
    tag = "v${finalAttrs.version}";
    hash = "sha256-a6xQKPAs708/WuQyYRyzNvgW4IIW1cNt/yZWAsj0k4U=";
  };

  cargoHash = "sha256-RlAOoAdIEQ5esB5CazZFu1uKgtoZBgkSva3akJfroy4=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    sqlite
    z3_5_4_1
  ];

  nativeCheckInputs = [
    cacert
    gitMinimal
    openssh
    writableTmpDirAsHomeHook
  ];

  postPatch = ''
    # fill in package version to Cargo
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.0.0"' 'version = "${finalAttrs.version}"'
    # z3 5.4.1 can exceed the 5s runtime_parity timeout under parallel test load
    substituteInPlace crates/openshell-prover/tests/runtime_parity.rs \
      --replace-fail 'Duration::from_secs(5)' 'Duration::from_secs(30)'
  '';

  cargoBuildFlags = [
    "--package"
    "openshell-cli"
  ];
  # also run openshell-prover tests to exercise the pinned z3 solver
  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "--package"
    "openshell-prover"
  ];

  env = {
    # docker image tag baked in at compile time, must match binary version
    OPENSHELL_IMAGE_TAG = finalAttrs.version;
  };

  doCheck = !stdenv.hostPlatform.isDarwin;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    z3 = z3_5_4_1;
    updateScript = nix-update-script {
      # skip the rolling `dev` prerelease
      extraArgs = [
        "--version-regex"
        "^v([0-9]+\\.[0-9]+\\.[0-9]+)$"
      ];
    };
  };

  meta = {
    changelog = "https://github.com/ai-openshell/openshell/releases/tag/v${finalAttrs.version}";
    description = "The safe, private runtime for autonomous AI agents.";
    homepage = "https://docs.nvidia.com/openshell/latest/";
    license = lib.licenses.asl20;
    longDescription = ''
      NVIDIA OpenShell is an open source runtime to build and deploy autonomous,
      self-evolving agents more safely. OpenShell sits between your agent and
      your infrastructure to govern how the agent executes, what the agent can
      see and do, and where inference goes. It enables claws to run in isolated
      sandboxes, with fine-grained control over privacy and security.
    '';
    maintainers = with lib.maintainers; [
      bad3r
      wishstudio
    ];
    mainProgram = "openshell";
    platforms = lib.platforms.all;
  };
})
