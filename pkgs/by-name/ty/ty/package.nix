{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  # nativeBuildInputs
  installShellFiles,
  pkg-config,

  # buildInputs
  rust-jemalloc-sys,
  zstd,

  buildPackages,
  versionCheckHook,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ty";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.0";
=======
<<<<<<< HEAD
  version = "1.1.0";
=======
  version = "1.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.0";
=======
  version = "1.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "astral-sh";
    repo = "ty";
    tag = finalAttrs.version;
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-gbk9L2bvBK9/XxK3FObkxdYEMnkgEiHpekMAP/m+nkA=";
=======
<<<<<<< HEAD
    hash = "sha256-gbk9L2bvBK9/XxK3FObkxdYEMnkgEiHpekMAP/m+nkA=";
=======
    hash = "sha256-WVDjmwGIP687xPA2a93CEQUwJ+sOxjdjRU+vgmMzbdU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-WVDjmwGIP687xPA2a93CEQUwJ+sOxjdjRU+vgmMzbdU=";
=======
    hash = "sha256-gbk9L2bvBK9/XxK3FObkxdYEMnkgEiHpekMAP/m+nkA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # For Darwin platforms, remove the integration test for file notifications,
  # as these tests fail in its sandboxes.
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    rm ${finalAttrs.cargoRoot}/crates/ty/tests/file_watching.rs
  '';

  cargoRoot = "ruff";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoBuildFlags = [ "--package=ty" ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-gYEI9id7NhrMcPfYJgnGngM+U3cbpIqdiU6AiOgtgFg=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-gYEI9id7NhrMcPfYJgnGngM+U3cbpIqdiU6AiOgtgFg=";
=======
  cargoHash = "sha256-MVoTnZ84qyeQHFQ/vECP1yZ8GPzVGQ4QOT7MFxVe3cU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-MVoTnZ84qyeQHFQ/vECP1yZ8GPzVGQ4QOT7MFxVe3cU=";
=======
  cargoHash = "sha256-gYEI9id7NhrMcPfYJgnGngM+U3cbpIqdiU6AiOgtgFg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    rust-jemalloc-sys
    zstd
  ];

  # `ty`'s tests use `insta-cmd`, which depends on the structure of the `target/` directory,
  # and also fails to find the environment variable `$CARGO_BIN_EXE_ty`, which leads to tests failing.
  # Instead, we specify the path ourselves and forgo the lookup.
  # As the patches occur solely in test code, they have no effect on the packaged `ty` binary itself.
  #
  # `stdenv.hostPlatform.rust.cargoShortTarget` is taken from `cargoSetupHook`'s `installPhase`,
  # which constructs a path as below to reference the built binary.
  preCheck = ''
    export CARGO_BIN_EXE_ty="$PWD"/target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/ty
  '';

  cargoTestFlags = [
    "--package=ty" # CLI tests; file-watching tests only on Linux platforms
    "--package=ty_python_semantic" # core type checking tests
    "--package=ty_test" # test framework tests
  ];

  checkFlags = [
    # Flaky:
    # called `Result::unwrap()` on an `Err` value: Os { code: 26, kind: ExecutableFileBusy, message: "Text file busy" }
    "--skip=python_environment::ty_environment_and_active_environment"
    "--skip=python_environment::ty_environment_and_discovered_venv"
    "--skip=python_environment::ty_environment_is_only_environment"
    "--skip=python_environment::ty_environment_is_system_not_virtual"
    "--skip=python_environment::ty_system_environment_and_local_venv"

    # flaky: unmatched assertion: revealed: Literal[1]
    "--skip=mdtest::generics/pep695/functions.md"

    # flaky: https://github.com/astral-sh/ty/issues/1540
    # fails with: Indexed project files contains '/build/.tmpOzGFH2/project/bar/baz.py' which was not expected.
    "--skip=unix::symlink_inside_project"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd ty \
        --bash <(${emulator} $out/bin/ty generate-shell-completion bash) \
        --fish <(${emulator} $out/bin/ty generate-shell-completion fish) \
        --zsh <(${emulator} $out/bin/ty generate-shell-completion zsh)
    ''
  );

  passthru = {
    updateScript = nix-update-script { };

    tests = lib.optionalAttrs stdenv.hostPlatform.isLinux {
      # ensure that an update doesn't break run-virtiofsd-qemu or the test-driver.
      nixos-test-driver-busybox = nixosTests.nixos-test-driver.busybox;
      # ensure that an update doesn't break run-nspawn.
      nixos-test-simple-container = nixosTests.simple-container;
    };
  };

  requiredSystemFeatures = [ "big-parallel" ];

  meta = {
    description = "Extremely fast Python type checker and language server, written in Rust";
    homepage = "https://github.com/astral-sh/ty";
    changelog = "https://github.com/astral-sh/ty/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "ty";
    maintainers = with lib.maintainers; [
      bengsparks
      ddogfoodd
      figsoda
      GaetanLepage
    ];
  };
})
