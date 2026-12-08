{
  lib,
  stdenv,
  rustPlatform,
  rustfmt,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cuda-oxide";
  version = "0.5.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "cuda-rust";
    tag = "cuda-oxide/v${finalAttrs.version}";
    hash = "sha256-nXialeYbLsIz0JaD9uudY2bveagIPT23+8gSX29mCmk=";
  };

  # The repository is now a monorepo; cargo-oxide lives in the cuda-oxide workspace
  sourceRoot = "${finalAttrs.src.name}/cuda-oxide";

  cargoHash = "sha256-ADs10Bi7ACwP+tQLpf2k2sbaLJ3H7SStqodwBmWbLsY=";

  cargoBuildFlags = [
    "--package=cargo-oxide"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeCheckInputs = [
    rustfmt
  ];

  checkFlags = [
    # The built artifacts are not found at their expected location in the sandbox
    "--skip=commands::tests::dashed_custom_profile_builds_with_the_pins_in_force"
    "--skip=commands::tests::release_depfile_path_matches_real_cargo_uplift_for_hyphenated_bin"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Illegal byte sequence (APFS does not allow non-UTF-8 file names)
    "--skip=commands::tests::toolkit_resolution_preserves_non_unicode_explicit_paths"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "cuda-oxide/v(.*)"
    ];
  };

  meta = {
    description = "Experimental Rust-to-CUDA compiler that lets you write (SIMT) GPU kernels in safe(ish), idiomatic Rust";
    homepage = "https://github.com/NVIDIA/cuda-rust";
    changelog = "https://github.com/NVIDIA/cuda-rust/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      ethancedwards8
    ];
    teams = with lib.teams; [ cuda ];
    mainProgram = "cargo-oxide";
  };
})
