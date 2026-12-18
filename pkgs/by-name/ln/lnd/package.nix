{
  buildGo127Module,
  buildPackages,
  fetchFromGitHub,
  fetchurl,
  lib,
  tags ? [
    # `RELEASE_TAGS` from https://github.com/lightningnetwork/lnd/blob/master/make/release_flags.mk
    "autopilotrpc"
    "chainrpc"
    "invoicesrpc"
    "kvdb_etcd"
    "kvdb_postgres"
    "kvdb_sqlite"
    "monitoring"
    "neutrinorpc"
    "peersrpc"
    "signrpc"
    "walletrpc"
    "watchtowerrpc"
    # Extra tags useful for testing
    "routerrpc"
  ],
}:

let
  # LND requires Go 1.27.5; release-26.11 still packages Go 1.27.4.
  buildGoModule = buildGo127Module.override (
    lib.optionalAttrs (lib.versionOlder buildPackages.go_1_27.version "1.27.5") {
      go = buildPackages.go_1_27.overrideAttrs {
        version = "1.27.5";
        src = fetchurl {
          url = "https://go.dev/dl/go1.27.5.src.tar.gz";
          hash = "sha256-cri6xmlmaxpycG8HA7q/iTbzFhg6/UzcR5rbKlmzR3k=";
        };
      };
    }
  );
in
buildGoModule (finalAttrs: {
  pname = "lnd";
  version = "0.22.0-beta";

  src = fetchFromGitHub {
    owner = "lightningnetwork";
    repo = "lnd";
    rev = "v${finalAttrs.version}";
    hash = "sha256-I3NXlnjxgozpyczg9eQq8YtwujL0eNlQ9KPBdKs3DxI=";
  };

  vendorHash = "sha256-Mo4zI5q0yzo0GxTxUCDUqivDZ0YWTB0Y7IpjuoQ+Urc=";

  subPackages = [
    "cmd/lncli"
    "cmd/lnd"
  ];

  env.CGO_ENABLED = 0;

  inherit tags;

  meta = {
    description = "Lightning Network Daemon";
    homepage = "https://github.com/lightningnetwork/lnd";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      cypherpunk2140
      prusnak
    ];
    mainProgram = "lnd";
  };
})
