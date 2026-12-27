{
  generateProtobufCode,
  version,
  zitadelRepo,
}:

{
  stdenv,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_10,
  nodejs,

  grpc-gateway,
  protoc-gen-es,
  protoc-gen-grpc-web,
  protoc-gen-js,
}:

let
  pnpm = pnpm_10;

  # Generated code for the API v1 endpoints, used by the console directly.
  protobufGenerated = generateProtobufCode {
    pname = "zitadel-console";
    inherit version;
    nativeBuildInputs = [
      grpc-gateway
      protoc-gen-grpc-web
      protoc-gen-js
    ];
    workDir = "console";
    bufArgs = "../proto --include-imports --include-wkt";
    outputPath = "src/app/proto";
    hash = "sha256-rKUvvJU/edaAtlTGYD11YXZ+//0f6BEeyUHNbZ8aZFI=";
  };

  # Generated code for the @zitadel/proto workspace package, used by the
  # console through @zitadel/client.
  protobufGeneratedEs = generateProtobufCode {
    pname = "zitadel-proto-es";
    inherit version;
    nativeBuildInputs = [ protoc-gen-es ];
    workDir = "packages/zitadel-proto";
    bufArgs = "../../proto";
    installPhase = ''
      mkdir $out
      cp -r cjs es types $out
    '';
    hash = "sha256-wqi93eg0rG01kvKV84XeZ7og+L74NTHpLsw7bw47LwY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zitadel-console";
  inherit version;

  src = zitadelRepo;

  pnpmWorkspaces = [ "@zitadel/console..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 3;
    hash = "sha256-HD7xb5P1Kii79SCLsGBYuJVV1zG9AEBuVML4ytvWt4k=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
  ];

  env = {
    CI = true;
    NG_CLI_ANALYTICS = "false";
  };

  buildPhase = ''
    runHook preBuild

    cp -r ${protobufGenerated} console/src/app/proto
    cp -r ${protobufGeneratedEs}/* packages/zitadel-proto/
    chmod -R u+w console/src/app/proto packages/zitadel-proto

    pnpm --filter @zitadel/client build
    pnpm --filter @zitadel/console build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    cp -r console/dist/console "$out"
    runHook postInstall
  '';
})
