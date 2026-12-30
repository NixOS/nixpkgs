{
  lib,
  rustPlatform,
  fetchurl,
  fetchFromGitHub,
  aws-lc,
  pkg-config,
  zstd,
  nix-update-script,
  nixosTests,
}:
let
  # As per https://github.com/Pumpkin-MC/Pumpkin/blob/master/flake.nix :
  # > The vanilla datapack is not in the repository. The pumpkin-data build script
  # > downloads the server jar for it, which the build sandbox forbids, so fetch the
  # > jar here and hand it to the script. Keep the url and hash in step with
  # > MC_VERSION in crates/pumpkin-data/build.rs.
  #
  # (The license should stay the same however, since this jar file is only used for building
  # pumpkin's binary, and not redistributed)
  minecraft-server-jar = fetchurl {
    url = "https://piston-data.mojang.com/v1/objects/61082a6d523bb729ae1e775a0c3c74bdee576c27/server.jar";
    hash = "sha256-G3EIAi1ziqVYrkg0zDYfn8AIL2O51JYvIbGRhm5iRl0=";
  };
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pumpkin";
  version = "0.3.0+26.4-26.70";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Pumpkin-MC";
    repo = "Pumpkin";
    tag = finalAttrs.version;
    hash = "sha256-+n2KOyaW1CxyEPu94kU+K/DL/Uo914hFY41Ae8eNBNQ=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-ytZNjOohzpzThcQkQnloN1vGzLayLvnaqByEMUD5gw8=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  cargoBuildFlags = [
    "--package"
    "pumpkin"
  ];

  cargoTestFlags = [
    "--package"
    "pumpkin"
    "--"
    # Tests that can't succeed without network access
    "--skip=telemetry::tests::telemetry_client_send_heartbeat_and_shutdown"
    "--skip=update_checker::tests::check_for_updates_http"
  ];

  # ice_socket_uses_the_shared_udp_port binds a UDP socket on 127.0.0.1
  __darwinAllowLocalNetworking = true;

  # Flags taken from https://github.com/Pumpkin-MC/Pumpkin/blob/master/flake.nix :
  env = {
    # Reduce peak RAM usage during the build
    CARGO_PROFILE_RELEASE_LTO = "thin";
    # Split codegen into more units (should reduce memory peak)
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    # Provide the `server.jar` we downloaded
    PUMPKIN_MINECRAFT_SERVER_JAR = minecraft-server-jar;
  };

  doCheck = true;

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
      mael-queau
    ];
    mainProgram = "pumpkin";
    platforms = lib.platforms.unix;
  };
})
