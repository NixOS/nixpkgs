{
  lib,
  pkgsStatic,
  fetchFromGitHub,
}:

pkgsStatic.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rcp";
  version = "0.44.0";

  src = fetchFromGitHub {
    owner = "wykurz";
    repo = "rcp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-8RVy2lujLmYQs/U0B6TOlweUnmTrw3KZD8tsjuHHXyw=";
  };

  cargoHash = "sha256-EVNzN37uXuYXpKeqCUyCqr+FWuHk9CDTIxLGPkkULxY=";

  # Omit heavy/harness-only `extended-tests` suites without changing production binaries.
  buildNoDefaultFeatures = true;

  # Enable upstream's Nix sandbox test filter without replacing nixpkgs'
  # target-specific Rust flags. Keep rustflags identical in both phases, and
  # disable ThinLTO, heavy -O3 passes, and DWARF emission for test executables only.
  cargoBuildFlags = [
    "--config"
    ''target.'cfg(all())'.rustflags=["--cfg","tokio_unstable","--cfg","rcp_nix_sandbox"]''
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "--config"
    "profile.release.lto=false"
    "--config"
    "profile.release.opt-level=1"
    "--config"
    "profile.release.debug=0"
  ];

  # fixtures that mutate process-global admission, congestion, hook and file-descriptor
  # state are only supported under nextest's process isolation or single-threaded libtest
  dontUseCargoParallelTests = true;

  # Keep the static executable package free of runtime dependencies.
  allowedReferences = [ ];

  meta = {
    changelog = "https://github.com/wykurz/rcp/releases/tag/v${finalAttrs.version}";
    description = "Tools to efficiently copy, remove and link large filesets";
    homepage = "https://github.com/wykurz/rcp";
    license = lib.licenses.mit;
    mainProgram = "rcp";
    maintainers = with lib.maintainers; [ wykurz ];
    # procfs only supports Linux and Android
    broken = pkgsStatic.stdenv.hostPlatform.isDarwin;
  };
})
