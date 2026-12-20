{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  cyrus_sasl,
  libevent,
  nix-update-script,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.6.47";
  pname = "memcached";

  src = fetchurl {
    url = "https://memcached.org/files/memcached-${finalAttrs.version}.tar.gz";
    hash = "sha256-Go7PQjtSgUf4+3oe82Io4J5wXKWPj4qi78CefUO1sT4=";
  };

  configureFlags = [
    "ac_cv_c_endian=${if stdenv.hostPlatform.isBigEndian then "big" else "little"}"
  ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    cyrus_sasl
    libevent
  ];

  strictDeps = true;

  env.NIX_CFLAGS_COMPILE = toString (
    [ "-Wno-error=deprecated-declarations" ] ++ lib.optional stdenv.hostPlatform.isDarwin "-Wno-error"
  );

  __structuredAttrs = true;

  meta = {
    description = "Distributed memory object caching system";
    homepage = "http://memcached.org/";
    license = lib.licenses.bsd3;
    maintainers = [ ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "memcached";
  };
  passthru = {
    tests = {
      smoke-tests = nixosTests.memcached;
    };
    updateScript = nix-update-script {
      extraArgs = [ "--url=https://github.com/memcached/memcached" ];
    };
  };
})
