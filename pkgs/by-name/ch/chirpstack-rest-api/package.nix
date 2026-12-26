{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "chirpstack-rest-api";
  version = "4.20.2";

  src = fetchFromGitHub {
    owner = "chirpstack";
    repo = "chirpstack-rest-api";
    rev = "v${finalAttrs.version}";
    hash = "sha256-TiWTgZaOZv1CdKmSv7RvTroM7DerrsCwgbTZ6dUk1zs=";
  };

  vendorHash = "sha256-YP9TaGFC18mnRfJwWiiptvUVSo00T1K1aaJC57urY+o=";

  ldflags = [
    "-s"
    "-w"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "gRPC API to REST proxy for Chirpstack";
    homepage = "https://www.chirpstack.io/";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.stv0g ];
    mainProgram = "chirpstack-rest-api";
  };
})
