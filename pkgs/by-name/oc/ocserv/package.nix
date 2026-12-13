{
  lib,
  stdenv,
  fetchFromGitLab,
  meson,
  pkg-config,
  ipcalc,
  nettle,
  gnutls,
  libev,
  protobufc,
  guile,
  geoip,
  libseccomp,
  gperf,
  readline,
  lz4,
  ronn,
  pam,
  libxcrypt,
  oath-toolkit,
  radcli,
  krb5,
  libtasn1,
  libnl,
  libmaxminddb,
  systemdLibs,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocserv";
  version = "1.6.1";

  src = fetchFromGitLab {
    owner = "openconnect";
    repo = "ocserv";
    tag = finalAttrs.version;
    hash = "sha256-OthfOWjfPs/KLh6Tn04QgGq2ijiTl3unt4sBfFdlLnw=";
  };

  nativeBuildInputs = [
    meson
    gperf
    pkg-config
    ronn
    ninja
    protobufc
    libtasn1
  ];
  buildInputs = [
    libtasn1
    ipcalc
    nettle
    gnutls
    libev
    guile
    geoip
    libseccomp
    readline
    lz4
    pam
    libxcrypt
    oath-toolkit
    radcli
    krb5
    libnl
    libmaxminddb
    systemdLibs
  ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    homepage = "https://gitlab.com/openconnect/ocserv";
    license = lib.licenses.gpl2Plus;
    description = "OpenConnect VPN server (ocserv), a server for the OpenConnect VPN client";
    maintainers = with lib.maintainers; [ neverbehave ];
  };
})
