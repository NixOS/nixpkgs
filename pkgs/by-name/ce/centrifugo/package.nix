{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
  testers,
  centrifugo,
}:
let
  # Inspect build flags with `go version -m centrifugo`.
  statsEndpoint = "https://graphite-prod-01-eu-west-0.grafana.net/graphite/metrics,https://stats.centrifugal.dev/usage";
  statsToken =
    "425599:eyJrIjoi"
    + "OWJhMTcyZGNjN2FkYjEzM2E1OTQwZjIyMTU3MTBjMjUyYzAyZWE2MSIsIm4iOiJVc2FnZSBTdGF0cyIsImlkIjo2NDUzOTN9";
in
buildGoModule (
  finalAttrs:
  {
    pname = "centrifugo";
    version = "6.9.6";

    src = fetchFromGitHub {
      owner = "centrifugal";
      repo = "centrifugo";
      rev = "v${finalAttrs.version}";
      hash = "sha256-Tx64oIRGVymqhMHZ8xv8axhAiENbMszna1uj9gdSteE=";
    };

    vendorHash = "sha256-Ps9twv+q0looN4WHr4wYof1ri/Xy99M13zMpZDItLOQ=";

    ldflags = [
      "-s"
      "-w"
      "-X=github.com/centrifugal/centrifugo/v6/internal/build.Version=${finalAttrs.version}"
      "-X=github.com/centrifugal/centrifugo/v6/internal/build.UsageStatsEndpoint=${statsEndpoint}"
      "-X=github.com/centrifugal/centrifugo/v6/internal/build.UsageStatsToken=${statsToken}"
    ];

    excludedPackages = [
      "./internal/gen/api"
    ];

    __darwinAllowLocalNetworking = true;

    passthru = {
      updateScript = nix-update-script { };
      tests = {
        inherit (nixosTests) centrifugo;
        version = testers.testVersion {
          package = centrifugo;
          command = "centrifugo version";
          version = "v${finalAttrs.version}";
        };
      };
    };

    meta = {
      description = "Scalable real-time messaging server";
      homepage = "https://centrifugal.dev";
      changelog = "https://github.com/centrifugal/centrifugo/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.asl20;
      maintainers = [
        lib.maintainers.tie
        lib.maintainers.valodim
      ];
      mainProgram = "centrifugo";
    };
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    checkFlags = [
      # QUIC over loopback is denied by the sandbox
      "-skip=^TestWebTransportWithLogMiddleware$"
    ];
  }
)
