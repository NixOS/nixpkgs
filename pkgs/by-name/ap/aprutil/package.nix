{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  apr,
  expat,
  gnused,
  sslSupport ? true,
  openssl,
  bdbSupport ? true,
  db,
  ldapSupport ? !stdenv.hostPlatform.isCygwin,
  openldap,
  libiconv,
  libxcrypt,
  cyrus_sasl,
  autoreconfHook,
  testers,
}:

assert sslSupport -> openssl != null;
assert bdbSupport -> db != null;
assert ldapSupport -> openldap != null;

stdenv.mkDerivation (finalAttrs: {
  pname = "apr-util";
  version = "1.6.5";

  src = fetchurl {
    url = "mirror://apache/apr/apr-util-${finalAttrs.version}.tar.bz2";
    hash = "sha256-lt4d1vagR20tLnlkkm2MHdw7sOIQ4bGBLTulpFSjkuI=";
  };

  patches = [
    ./fix-libxcrypt-build.patch
  ]
  ++ lib.optional stdenv.hostPlatform.isFreeBSD ./include-static-dependencies.patch;

  env.NIX_CFLAGS_LINK = toString [ "-lcrypt" ];

  outputs = [
    "out"
    "dev"
  ];
  outputBin = "dev";

  nativeBuildInputs = [
    makeWrapper
    autoreconfHook
  ];

  strictDeps = true;

  configureFlags = [
    "--with-apr=${apr.dev}"
    "--with-expat=${expat.dev}"
  ]
  ++ lib.optional (!stdenv.hostPlatform.isCygwin) "--with-crypto"
  ++ lib.optional sslSupport "--with-openssl=${openssl.dev}"
  ++ lib.optional bdbSupport "--with-berkeley-db=${db.dev}"
  ++ lib.optional ldapSupport "--with-ldap=ldap"
  ++ lib.optionals stdenv.hostPlatform.isCygwin [
    "--without-pgsql"
    "--without-sqlite2"
    "--without-sqlite3"
    "--without-freetds"
    "--without-berkeley-db"
    "--without-crypto"
  ];

  postConfigure = ''
    echo '#define APR_HAVE_CRYPT_H 1' >> confdefs.h
  ''
  +
    # For some reason, db version 6.9 is selected when cross-compiling.
    # It's unclear as to why, it requires someone with more autotools / configure knowledge to go deeper into that.
    # Always replacing the link flag with a generic link flag seems to help though, so let's do that for now.
    lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
      substituteInPlace Makefile \
        --replace-fail "-ldb-6.9" "-ldb"
      substituteInPlace apu-1-config \
        --replace-fail "-ldb-6.9" "-ldb"
    '';

  propagatedBuildInputs = [
    apr
    expat
    libiconv
    libxcrypt
  ]
  ++ lib.optional sslSupport openssl
  ++ lib.optional bdbSupport db
  ++ lib.optional ldapSupport openldap
  ++ lib.optional stdenv.hostPlatform.isFreeBSD cyrus_sasl;

  postInstall = ''
    for f in $out/lib/*.la $out/lib/apr-util-1/*.la $dev/bin/apu-1-config; do
      substituteInPlace $f \
        --replace-fail "${expat.dev}/lib" "${expat.out}/lib" \
        --replace-fail "${db.dev}/lib" "${db.out}/lib" \
        --replace-fail "${openssl.dev}/lib" "${lib.getLib openssl}/lib"
    done

    # Give apr1 access to sed for runtime invocations.
    wrapProgram $dev/bin/apu-1-config --prefix PATH : "${gnused}/bin"
  '';

  enableParallelBuilding = true;

  passthru = {
    inherit sslSupport bdbSupport ldapSupport;
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://apr.apache.org/";
    description = "Companion library to APR, the Apache Portable Runtime";
    mainProgram = "apu-1-config";
    maintainers = [ ];
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    pkgConfigModules = [ "apr-util-1" ];
  };
})
