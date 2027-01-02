{
  lib,
  stdenv,
  go,
  docker,
  nixosTests,
}:

stdenv.mkDerivation {
  pname = "tarsum";
  inherit (docker) version;

  nativeBuildInputs = [ go ];
  outputChecks.out.disallowedReferences = [ go ];

  strictDeps = true;
  __structuredAttrs = true;

  dontUnpack = true;

  env = {
    CGO_ENABLED = 0;
    GOFLAGS = "-trimpath";
    GO111MODULE = "off";
  };

  buildPhase = ''
    runHook preBuild
    mkdir tarsum
    cd tarsum
    cp ${./tarsum.go} tarsum.go
    export GOPATH=$(pwd)
    export GOCACHE="$TMPDIR/go-cache"
    mkdir -p src/github.com/docker/docker/daemon/builder/remotecontext
    # We need to drop the internal as otherwise go refuses to use it.
    ln -sT ${docker.moby-src}/daemon/builder/remotecontext/internal/tarsum src/github.com/docker/docker/daemon/builder/remotecontext/tarsum
    go build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp tarsum $out/bin/
    runHook postInstall
  '';

  passthru = {
    tests = {
      dockerTools = nixosTests.docker-tools;
    };
  };

  meta = {
    platforms = go.meta.platforms;
    mainProgram = "tarsum";
    license = with lib.licenses; [
      asl20 # upstream
      mit # nixpkgs wrapper
    ];
  };
}
