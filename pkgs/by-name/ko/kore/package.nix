{
  lib,
  stdenv,
  fetchFromGitHub,
  openssl,
  curl,
  libpq,
  yajl,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kore";
  version = "4.3.0";

  src = fetchFromGitHub {
    owner = "jorisvink";
    repo = "kore";
    tag = finalAttrs.version;
    hash = "sha256-w72p9fvHqAsNTcFyg3B/QynxZsMXTU4D74+Z6jc3gGw=";
  };

  buildInputs = [
    openssl
    curl
    libpq
    yajl
  ];

  nativeBuildInputs = [
    libpq.pg_config
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "ACME=1"
    "CURL=1"
    "TASKS=1"
    "PGSQL=1"
    "JSONRPC=1"
    "DEBUG=1"
  ];

  env.NIX_CFLAGS_COMPILE = toString (
    [
      "-Wno-error=deprecated-declarations"
    ]
    ++ lib.optionals stdenv.cc.isGNU [
      "-Wno-error=pointer-compare"
      "-Wno-error=discarded-qualifiers"
    ]
    ++ lib.optionals stdenv.cc.isClang [
      "-Wno-error=incompatible-pointer-types-discards-qualifiers"
    ]
  );

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=^(\\d+\\.\\d+\\.\\d+)$" ];
  };

  meta = {
    # last successful hydra build on darwin was in 2025
    broken = stdenv.hostPlatform.isDarwin;
    description = "Easy to use web application framework for C";
    homepage = "https://kore.io";
    license = lib.licenses.isc;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ johnmh ];
  };
})
