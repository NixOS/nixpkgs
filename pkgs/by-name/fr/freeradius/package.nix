{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  bsd-finger,
  perl,
  talloc,
  linkOpenssl ? true,
  openssl,
  withCap ? true,
  libcap,
  withCollectd ? false,
  collectd,
  withJson ? false,
  json_c,
  withLdap ? true,
  openldap,
  withMemcached ? false,
  libmemcached,
  withMysql ? false,
  libmysqlclient,
  withPostgresql ? false,
  libpq,
  withPcap ? true,
  libpcap,
  withRedis ? false,
  hiredis,
  withRest ? false,
  curl,
  withSqlite ? true,
  sqlite,
  withYubikey ? false,
  libyubikey,
  nixosTests,
}:

assert withRest -> withJson;

stdenv.mkDerivation rec {
  pname = "freeradius";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.2.10";
=======
<<<<<<< HEAD
  version = "3.2.10";
=======
  version = "3.2.11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.2.11";
=======
  version = "3.2.10";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "FreeRADIUS";
    repo = "freeradius-server";
    tag = "release_${lib.replaceStrings [ "." ] [ "_" ] version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-+pFV6dDnL7T5G309cLACa+/0vGppCEdk3ghOQhgSjTs=";
=======
<<<<<<< HEAD
    hash = "sha256-+pFV6dDnL7T5G309cLACa+/0vGppCEdk3ghOQhgSjTs=";
=======
    hash = "sha256-Hhm8ne9ZY8K+mGNSzA3Gs4j7QBcaUxPPpleaJqfDcuU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Hhm8ne9ZY8K+mGNSzA3Gs4j7QBcaUxPPpleaJqfDcuU=";
=======
    hash = "sha256-+pFV6dDnL7T5G309cLACa+/0vGppCEdk3ghOQhgSjTs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    openssl
    talloc
    bsd-finger
    perl
  ]
  ++ lib.optional withCap libcap
  ++ lib.optional withCollectd collectd
  ++ lib.optional withJson json_c
  ++ lib.optional withLdap openldap
  ++ lib.optional withMemcached libmemcached
  ++ lib.optional withMysql libmysqlclient
  ++ lib.optional withPostgresql libpq
  ++ lib.optional withPcap libpcap
  ++ lib.optional withRedis hiredis
  ++ lib.optional withRest curl
  ++ lib.optional withSqlite sqlite
  ++ lib.optional withYubikey libyubikey;

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
  ]
  ++ lib.optional (!linkOpenssl) "--with-openssl=no";

  postPatch = ''
    substituteInPlace src/main/checkrad.in \
      --replace "/usr/bin/finger" "${bsd-finger}/bin/finger"
  '';

  # By default, freeradius will generate Diffie-Hellman parameters and
  # self-signed TLS certificates during installation. We don't want
  # this, for several reasons:
  # - reproducibility (random generation)
  # - we don't want _anybody_ to use a cert where the private key is on our public binary cache!
  # - we don't want the certs to change each time the package is rebuilt
  # So let's avoid anything getting into our output.
  makeFlags = [ "LOCAL_CERT_FILES=" ];

  installFlags = [
    "sysconfdir=\${out}/etc"
    "localstatedir=\${TMPDIR}"
    "INSTALL_CERT_FILES=" # see comment at makeFlags
  ];

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ];

  passthru.tests = {
    inherit (nixosTests.networking.networkmanager)
      eap
      eapFiles
      ;
  };

  meta = {
    homepage = "https://freeradius.org/";
    description = "Modular, high performance free RADIUS suite";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = with lib.platforms; linux;
  };
}
## TODO: include windbind optionally (via samba?)
## TODO: include oracle optionally
## TODO: include ykclient optionally
