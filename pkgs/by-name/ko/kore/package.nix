{
  lib,
  stdenv,
  fetchurl,
  openssl,
  curl,
  libpq,
  yajl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kore";
  version = "4.3.0";

  src = fetchurl {
    url = "https://kore.io/releases/kore-${finalAttrs.version}.tar.gz";
    hash = "sha256-lPdn6xE/LJehM7lgnHjE43lcQg3IcmFU7c5Jll32uO0=";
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
