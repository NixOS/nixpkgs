{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  libiconv,
  useMimalloc ? false,
  doCheck ? true,
  nix-update-script,
  versionCheckHook,
  rust-analyzer,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rust-analyzer-unwrapped";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2026-12-07";

  cargoHash = "sha256-fNsGx1llOkvN7ojjNwoCSpCTDGt0zr3JGYUZEETQrZk=";
=======
<<<<<<< HEAD
  version = "2026-12-07";

  cargoHash = "sha256-fNsGx1llOkvN7ojjNwoCSpCTDGt0zr3JGYUZEETQrZk=";
=======
  version = "2026-12-14";

  cargoHash = "sha256-dlKrCvX0BVwY0LonYoKQVJf7p0BCHLdQdOsmIpdeahU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2026-12-14";

  cargoHash = "sha256-dlKrCvX0BVwY0LonYoKQVJf7p0BCHLdQdOsmIpdeahU=";
=======
  version = "2026-12-07";

  cargoHash = "sha256-fNsGx1llOkvN7ojjNwoCSpCTDGt0zr3JGYUZEETQrZk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "rust-lang";
    repo = "rust-analyzer";
    rev = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-fNGYi66o5X8i9zzaIiTPjlUW5mekpgVaQsP/JjhEMxU=";
=======
<<<<<<< HEAD
    hash = "sha256-fNGYi66o5X8i9zzaIiTPjlUW5mekpgVaQsP/JjhEMxU=";
=======
    hash = "sha256-qQ9AgsSQTbAjZoMswLVI6NJkX8BhGL7+cxvUCBKeKvg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-qQ9AgsSQTbAjZoMswLVI6NJkX8BhGL7+cxvUCBKeKvg=";
=======
    hash = "sha256-fNGYi66o5X8i9zzaIiTPjlUW5mekpgVaQsP/JjhEMxU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoBuildFlags = [
    "--bin"
    "rust-analyzer"
    "--bin"
    "rust-analyzer-proc-macro-srv"
  ];
  cargoTestFlags = [
    "--package"
    "rust-analyzer"
    "--package"
    "proc-macro-srv-cli"
  ];

  # Code format check requires more dependencies but don't really matter for packaging.
  # So just ignore it.
  checkFlags = [ "--skip=tidy::check_code_formatting" ];

  nativeBuildInputs = lib.optional useMimalloc cmake;

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  buildFeatures = lib.optional useMimalloc "mimalloc";

  env.CFG_RELEASE = finalAttrs.version;

  inherit doCheck;
  preCheck = lib.optionalString doCheck ''
    export RUST_SRC_PATH=${rustPlatform.rustLibSrc}
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };

    tests.neovim-lsp = callPackage ./test-neovim-lsp.nix {
      rust-analyzer = rust-analyzer.override {
        rust-analyzer-unwrapped = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "Language server for the Rust language";
    homepage = "https://rust-analyzer.github.io";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = with lib.maintainers; [
      diogotcorreia
      oxalica
    ];
    mainProgram = "rust-analyzer";
  };
})
