{
  lib,
  rustPlatform,
  seaweedfs,
  pkg-config,
  protobuf,
  aws-lc,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  inherit (seaweedfs) version src;
  __structuredAttrs = true;

  pname = "seaweedfs-volume";

  sourceRoot = "${finalAttrs.src.name}/seaweed-volume";

  cargoHash = "sha256-CadTGo5wL+AiR0ZIVjBT9bkmQ/0SdVQYJzdzGvQm3O0=";

  env.PROTOC = lib.getExe protobuf;

  nativeBuildInputs = [
    protobuf
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  meta = {
    inherit (seaweedfs.meta) homepage license maintainers;

    description = "weed-volume is a drop-in replacement for SeaweedFS's Go volume server";
    mainProgram = "weed-volume";
  };
})
