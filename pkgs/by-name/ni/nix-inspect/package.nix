{
  lib,
  rustPlatform,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  boost,
  nlohmann_json,
=======
<<<<<<< HEAD
  boost,
  nlohmann_json,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  boost,
  nlohmann_json,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nixVersions,
  pkg-config,
  meson,
  ninja,
  stdenv,
}:
let
  nixComponents = nixVersions.nixComponents_2_35;

  # Maintained fork of the original project from bluskript/nix-inspect
  src = fetchFromGitHub {
    owner = "rszyma";
    repo = "nix-inspect";
    rev = "975d2a97ccca17f2890820d47d34b436a723233d";
    hash = "sha256-r8BqSevdYFm5RfbFAaHbXzWaj8YvoLZYmhfbhTDlCdA=";
  };

  version = "0.1.2-unstable-2026-09-12";

  workerPackage = stdenv.mkDerivation {
    inherit src;

    pname = "nix-inspect-worker";
    inherit version;
    postPatch = ''
      cd worker
    '';

    nativeBuildInputs = [
      meson
      ninja
      pkg-config
    ];

    buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
      boost
      nlohmann_json
=======
<<<<<<< HEAD
      boost
      nlohmann_json
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      boost
      nlohmann_json
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      nixComponents.nix-main
      nixComponents.nix-store
      nixComponents.nix-expr
      nixComponents.nix-cmd
      nixComponents.nix-flake
    ];

    mesonBuildType = "release";
  };
in
rustPlatform.buildRustPackage {
  inherit src;
  pname = "nix-inspect";
  inherit version;

  cargoHash = "sha256-3FTlbWSA0SKCfunQDdXu9g2aQAdAIfOTq5qJbzrRPjc=";

  buildInputs = [ workerPackage ];

  postPatch = ''
    substituteInPlace src/workers.rs \
      --replace-fail 'env!("WORKER_BINARY_PATH")' '"${workerPackage}/bin/nix-inspect-worker"'
  '';

  meta = {
    description = "Interactive TUI for inspecting nix configs and other expressions";
    homepage = "https://github.com/rszyma/nix-inspect";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ blusk ];
    platforms = lib.platforms.unix;
    mainProgram = "nix-inspect";
  };
}
