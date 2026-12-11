{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pumpkin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.2.2+26.3-26.60";
=======
<<<<<<< HEAD
  version = "0.2.2+26.3-26.60";
=======
  version = "0.3.0+26.4-26.70";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.3.0+26.4-26.70";
=======
  version = "0.2.2+26.3-26.60";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Pumpkin-MC";
    repo = "Pumpkin";
    tag = "0.2.0+26.3-26.51";
    hash = "sha256-hV4xWPvdd/vdNEfR6fw0J6jk4JtHIfjC7XtyOLIy8d8=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-AgIPV5zexoA4OqTS4navDQM0U29Tg63JPnIjPrI4ssA=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  cargoBuildFlags = [
    "--package"
    "pumpkin"
  ];
  cargoTestFlags = [
    "--"
    # require network access / system CA certificates, fail in sandbox
    "--skip=license_checker_offline_and_grace_period"
    "--skip=telemetry::tests::telemetry_client_send_heartbeat_and_shutdown"
  ];

  doCheck = true;
  # ice_socket_uses_the_shared_udp_port binds a UDP socket on 127.0.0.1
  __darwinAllowLocalNetworking = true;

  env = {
    # reduce peak RAM usage during the build
    CARGO_PROFILE_RELEASE_LTO = "thin";
    # split codegen into more units (should reduce memory peak)
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    # rustc overflows its default 8 MiB stack on pumpkin-data's large generated matches
    RUST_MIN_STACK = 67108864;
  };

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      nixos = nixosTests.pumpkin;
    };
  };

  meta = {
    description = "Minecraft server built entirely in Rust, focused on performance, compatibility and configurability";
    homepage = "https://pumpkinmc.org/";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      DerGrumpf
      jk
    ];
    mainProgram = "pumpkin";
    platforms = lib.platforms.unix;
  };
})
