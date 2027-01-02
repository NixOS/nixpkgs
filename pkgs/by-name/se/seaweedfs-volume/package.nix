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

  cargoHash = "sha256-9ScMDE+1gVat103jvM2iDgy09ltabGZWym/dzPUA6uk=";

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
