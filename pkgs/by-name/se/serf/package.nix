{
  lib,
  stdenv,
  fetchurl,
  apr,
  scons,
  openssl,
  aprutil,
  zlib,
  libkrb5,
  pkg-config,
  libiconv,
  fetchpatch,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "serf";
  version = "1.3.10";

  src = fetchurl {
    url = "mirror://apache/serf/serf-${finalAttrs.version}.tar.bz2";
    hash = "sha256-voHvCLqiUW7Np2p3rffe97wyJ+61eLmjO0X3tB3AZOY=";
  };

  nativeBuildInputs = [
    pkg-config
    scons
  ];
  buildInputs = [
    apr
    openssl
    aprutil
    zlib
    libiconv
  ]
  ++ lib.optional (!stdenv.hostPlatform.isCygwin) libkrb5;

  strictDeps = true;

  patches = [
    ./scons.patch

    (fetchpatch {
      url = "https://src.fedoraproject.org/rpms/libserf/raw/rawhide/f/libserf-1.3.9-errgetfunc.patch";
      hash = "sha256-FQJvXOIZ0iItvbbcu4kR88j74M7fOi7C/0NN3o1/ub4=";
    })
  ];

  prefixKey = "PREFIX=";

  sconsFlags = [
    "APR=${apr.dev}/bin/apr-1-config"
    "APU=${aprutil.dev}/bin/apu-1-config"
    "CC=${stdenv.cc.targetPrefix}cc"
    "OPENSSL=${openssl}"
    "ZLIB=${zlib}"
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isCygwin) [
    "GSSAPI=${libkrb5.dev}"
  ];

  enableParallelBuilding = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "HTTP client library based on APR";
    homepage = "https://serf.apache.org/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      raskin
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    pkgConfigModules = [ "serf-1" ];
  };
})
