{
  stdenv,
  buildGoModule,
  callPackage,
  fetchFromGitHub,
  fetchpatch2,
  lib,

  buf,
  cacert,
  grpc-gateway,
  protoc-gen-connect-go,
  protoc-gen-go,
  protoc-gen-go-grpc,
  protoc-gen-validate,
  sass,
  statik,
  versionCheckHook,
}:

let
  version = "4.22.0";
  zitadelRepo = fetchFromGitHub {
    owner = "zitadel";
    repo = "zitadel";
    tag = "v${version}";
    hash = "sha256-NaXwu+s+X1WpIKbQAtbizyA1rMEpJ2BPJs2KGn5kvo4=";
  };
  goModulesHash = "sha256-I06cv6p8YkEiYEAVUS+Ad6LBL7YQNiHsbg3DwDNY5vY=";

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
    hash = "sha256-zmPiMOg+WXzIC1gmaeFZjOSk+hLgNiLrNPF5GxNCZGw=";
  };
in
buildGoModule rec {
  pname = "zitadel";
  inherit version;

  src = zitadelRepo;

  patches = [
    # Fix setup of databases created by 2.71.x, which fails at step 64 with
    # "type eventstore.command2[] does not exist".
    # https://github.com/zitadel/zitadel/issues/13039
    (fetchpatch2 {
      name = "zitadel-setup-create-command2-type.patch";
      url = "https://github.com/zitadel/zitadel/commit/c4ac8a10324a6f4fcbaaf44b5aa4c97ceb2411df.patch?full_index=1";
      hash = "sha256-/ptaQgaCIVElv1xpEjd+HEr761FtnV9mheNW+mnqyZU=";
    })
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
    console = callPackage (import ./console.nix {
      inherit generateProtobufCode version zitadelRepo;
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
    maintainers = [ ];
    knownVulnerabilities = [
      "Zitadel has no active maintainer in nixpkgs and is not keeping up with the many reported vulnerabilities"
    ];
    mainProgram = "zitadel";
  };
}
