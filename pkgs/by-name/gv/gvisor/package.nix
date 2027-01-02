{
  lib,
  nixosTests,
  buildGoModule,
  fetchFromGitHub,
  iproute2,
  iptables,
  makeWrapper,
  procps,
  glibc,
}:

buildGoModule {
  pname = "gvisor";
  version = "20261207.4";

  # gvisor provides a synthetic go branch (https://github.com/google/gvisor/tree/go)
  # that can be used to build gvisor without bazel.
  # For updates, you should stick to the commits labeled "Merge release-** (automated)"

  src = fetchFromGitHub {
    owner = "google";
    repo = "gvisor";
    rev = "dc9e2b7582b3cbebd6a7752c0adafb2d9cf0628d";
    hash = "sha256-xOvAGagncBAEXZxTuHin8Dh8pknT8Q54DHKy6E45daY=";
  };

  # Replace the placeholder with the actual path to ldconfig
  postPatch = ''
    substituteInPlace runsc/container/container.go \
      --replace-fail '"/sbin/ldconfig"' '"${glibc}/bin/ldconfig"'
  '';

  vendorHash = "sha256-MmcRWoZqJiXMOlDpFAW1uQgiXtHAxJCjdlkJ9lPp9qg=";

  nativeBuildInputs = [ makeWrapper ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
  ];

  subPackages = [
    "runsc"
    "runsc/cmd/sentry"
    "runsc/checkpointgofer"
    "runsc/cmd/netgofer"
    "runsc/cmd/metricserver"
    "shim"
  ];

  postInstall = ''
    # Needed for the 'runsc do' subcommand
    wrapProgram $out/bin/runsc \
      --prefix PATH : ${
        lib.makeBinPath [
          iproute2
          iptables
          procps
        ]
      }
    mv $out/bin/shim $out/bin/containerd-shim-runsc-v1

    mkdir -p $out/bin/gvisor-bin

    mv $out/bin/sentry $out/bin/gvisor-bin/gvisor_sentry
    mv $out/bin/checkpointgofer $out/bin/gvisor-bin/checkpointgofer
    mv $out/bin/netgofer $out/bin/gvisor-bin/runsc-netgofer
    mv $out/bin/metricserver $out/bin/gvisor-bin/runsc-metric-server

    freestanding="-Os -ffreestanding -fno-sanitize=all -fno-stack-protector \
      -fno-asynchronous-unwind-tables -fno-unwind-tables -static -nostdlib \
      -nostartfiles -Wl,--build-id=none -Wl,--gc-sections -Wl,-n -Wl,-s \
      -fno-pie -no-pie"
    $CC $freestanding -o $out/bin/gvisor-bin/gvisor-sentry-prewarmer runsc/prewarmer/prewarmer.c
    $CC $freestanding -o $out/bin/gvisor-bin/runsc-fd-parking runsc/fdparking/fdparking.c
    $CC $freestanding -o $out/bin/gvisor-bin/gvisor-proc-umounter runsc/procumounter/procumounter.c
  '';

  # The go.mod that gVisor publishes is not `go mod tidy`-clean: it still
  # carries requirements that are not imported by any built package (for
  # example the Bazel-only `github.com/bazelbuild/rules_go`), which makes
  # `go mod vendor` fail. Tidy the module in the fixed-output module
  # derivation, carry the result along in the vendor directory, and restore it
  # before the main build. Doing this at build time (instead of with a static
  # patch) keeps the package updateable by the update bot.
  overrideModAttrs = oldAttrs: {
    # The main package's preBuild assumes vendor/ already exists. In the
    # module derivation it runs before `go mod vendor`, so disable it there.
    preBuild = "";
    postPatch = (oldAttrs.postPatch or "") + ''
      export GOCACHE=$TMPDIR/go-cache
      export GOPATH=$TMPDIR/go
      go mod tidy
    '';
    postBuild = (oldAttrs.postBuild or "") + ''
      cp go.mod go.sum vendor/
    '';
  };

  preBuild = ''
    chmod -R u+w vendor
    cp vendor/go.mod vendor/go.sum .
  '';

  passthru = {
    tests = { inherit (nixosTests) gvisor grist; };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Application Kernel for Containers";
    homepage = "https://github.com/google/gvisor";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      gpl
      icyguider
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
