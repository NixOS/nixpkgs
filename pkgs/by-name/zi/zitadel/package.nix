{
  stdenv,
  buildGoModule,
  callPackage,
  fetchFromGitHub,
  lib,

  buf,
  cacert,
  grpc-gateway,
  nixosTests,
  protoc-gen-connect-go,
  protoc-gen-es,
  protoc-gen-go,
  protoc-gen-go-grpc,
  protoc-gen-validate,
  sass,
  statik,
  versionCheckHook,
}:

let
  version = "4.23.2";
  zitadelRepo = fetchFromGitHub {
    owner = "zitadel";
    repo = "zitadel";
    tag = "v${version}";
    hash = "sha256-y849N/3wStjEOoKs2owdJInxfnf5fYjcsS7fQgyGiSA=";
  };
  goModulesHash = "sha256-53fKw49mEvJCXTUDsbu3qKvmzTARRKWwJVdz0Ca0nh8=";

  buildZitadelProtocGen =
    name:
    buildGoModule {
      pname = "protoc-gen-${name}";
      inherit version;

      src = zitadelRepo;

      proxyVendor = true;
      vendorHash = goModulesHash;

      buildPhase = ''
        go install internal/protoc/protoc-gen-${name}/main.go
      '';

      postInstall = ''
        mv $out/bin/main $out/bin/protoc-gen-${name}
      '';
    };

  protoc-gen-authoption = buildZitadelProtocGen "authoption";
  protoc-gen-zitadel = buildZitadelProtocGen "zitadel";

  # Buf downloads dependencies from an external repo - there doesn't seem to
  # really be any good way around it. We'll use a fixed-output derivation so it
  # can download what it needs, and output the relevant generated code for use
  # during the main build.
  generateProtobufCode =
    {
      pname,
      version,
      nativeBuildInputs ? [ ],
      bufArgs ? "",
      workDir ? ".",
      outputPath ? null,
      installPhase ? ''
        cp -r ${outputPath} $out
      '',
      hash,
    }:
    stdenv.mkDerivation {
      pname = "${pname}-buf-generated";
      inherit version;

      src = zitadelRepo;

      nativeBuildInputs = nativeBuildInputs ++ [
        buf
        cacert
      ];

      buildPhase = ''
        cd ${workDir}
        HOME=$TMPDIR buf generate ${bufArgs}
      '';

      inherit installPhase;

      outputHashMode = "recursive";
      outputHashAlgo = "sha256";
      outputHash = hash;
    };

  protobufGenerated = generateProtobufCode {
    pname = "zitadel";
    inherit version;
    nativeBuildInputs = [
      grpc-gateway
      protoc-gen-authoption
      protoc-gen-connect-go
      protoc-gen-go
      protoc-gen-go-grpc
      protoc-gen-validate
      protoc-gen-zitadel
    ];
    outputPath = ".artifacts";
    hash = "sha256-3/zXszpjZnrAT3A7fhsipg+NsjEsA9lwhMXVYt8ibvc=";
  };

  # Generated code for the @zitadel/proto workspace package, used through
  # @zitadel/client by the console and by zitadel-login.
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
    hash = "sha256-EsPCJUPti1tPFGvmN7v65JgjykanzGxscfTL34uuUIw=";
  };
in
buildGoModule rec {
  pname = "zitadel";
  inherit version;

  src = zitadelRepo;

  patches = [
    # Fix setup of databases created by 2.71.x, which fails at step 64 with
    # "type eventstore.command2[] does not exist". Upstream closed the pull
    # request without merging it, because it supports upgrading to 4.x only
    # by way of 3.4.x, which is not packaged here.
    # https://github.com/zitadel/zitadel/issues/13039
    # https://github.com/zitadel/zitadel/pull/13040
    ./setup-create-command2-type.patch
  ];

  nativeBuildInputs = [
    sass
    statik
  ];

  proxyVendor = true;
  vendorHash = goModulesHash;
  subPackages = [ "." ];
  ldflags = [ "-X 'github.com/zitadel/zitadel/cmd/build.version=${version}'" ];

  # Adapted from Makefile in repo, with dependency fetching and protobuf codegen
  # bits removed
  postPatch = ''
    substituteInPlace internal/api/ui/login/static/resources/generate.go \
      --replace-fail "go:generate pnpm sass" "go:generate sass"
  '';

  preBuild = ''
    mkdir -p pkg/grpc
    cp -r ${protobufGenerated}/grpc/github.com/zitadel/zitadel/pkg/grpc/* pkg/grpc
    mkdir -p openapi/v2/zitadel
    cp -r ${protobufGenerated}/grpc/zitadel/ openapi/v2/zitadel

    go generate internal/api/ui/login/static/resources/generate.go
    go generate internal/api/ui/login/statik/generate.go
    go generate internal/notification/statik/generate.go
    go generate internal/statik/generate.go

    mkdir -p apps/docs/content/apis/assets
    go run internal/api/assets/generator/asset_generator.go -directory=internal/api/assets/generator/ -assets=apps/docs/content/apis/assets/assets.mdx

    cp -r ${passthru.console}/* internal/api/ui/console/static
  '';

  doCheck = false;

  installPhase = ''
    mkdir -p $out/bin
    install -Dm755 $GOPATH/bin/zitadel $out/bin/
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = {
      inherit (nixosTests) zitadel;
    };
    inherit protobufGeneratedEs;
    console = callPackage (import ./console.nix {
      inherit
        generateProtobufCode
        protobufGeneratedEs
        version
        zitadelRepo
        ;
    }) { };
  };

  meta = {
    description = "Identity and access management platform";
    homepage = "https://zitadel.com/";
    downloadPage = "https://github.com/zitadel/zitadel/releases";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = [
      lib.licenses.agpl3Only
      # apps/docs, proto
      lib.licenses.asl20
      # packages/zitadel-client, packages/zitadel-proto (bundled into the console)
      lib.licenses.mit
    ];
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    maintainers = with lib.maintainers; [
      fraggerfox
      nrabulinski
    ];
    mainProgram = "zitadel";
  };
}
