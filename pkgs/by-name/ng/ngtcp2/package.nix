{
  lib,
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  brotli,
  libev,
  nghttp3,
  openssl,
  withJemalloc ? false,
  jemalloc,
  curl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ngtcp2";
  version = "1.26.0";

  src = fetchurl {
    url = "https://github.com/ngtcp2/ngtcp2/releases/download/v${finalAttrs.version}/ngtcp2-${finalAttrs.version}.tar.bz2";
    hash = "sha256-991AnizQ8a9Lx5C+Xjf2BsDoa19pkp0S4hUiCuFPINk=";
  };

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  # FindOpenSSL needs pkg-config to pick up -pthread for static BSD builds.
  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optional (stdenv.hostPlatform.isBSD && stdenv.hostPlatform.isStatic) pkg-config;

  buildInputs = [
    brotli
    libev
    nghttp3
    openssl
  ]
  ++ lib.optional withJemalloc jemalloc;

  strictDeps = true;

  cmakeFlags = [
    # The examples try to link against `ngtcp2_crypto_ossl` and `ngtcp2` libraries.
    # This works in the dynamic case where the targets have the same name, but not here where they're suffixed with `_static`.
    # The examples also use socket options like IP_PKTINFO that aren't available everywhere.
    (lib.cmakeBool "ENABLE_LIB_ONLY" (
      stdenv.hostPlatform.isStatic
      || stdenv.hostPlatform.isBSD
      || stdenv.hostPlatform.isCygwin
      || stdenv.hostPlatform.isWindows
    ))
    (lib.cmakeBool "ENABLE_SHARED_LIB" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeBool "ENABLE_STATIC_LIB" stdenv.hostPlatform.isStatic)
  ];

  doCheck = true;

  passthru.tests = {
    inherit curl;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/ngtcp2/ngtcp2";
    changelog = "https://github.com/ngtcp2/ngtcp2/releases/tag/v${finalAttrs.version}";
    description = "Implementation of the QUIC protocol (RFC9000)";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix ++ lib.platforms.windows;
    maintainers = with lib.maintainers; [ izorkin ];
  };
})
