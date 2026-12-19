{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  gnutls,
  openssl,
  pkg-config,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "librelp";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "rsyslog";
    repo = "librelp";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-O/7rzB5tnVH9ujk2q7FD2+ovAaiJ7OJ+WeuHGV7UJI8=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];
  buildInputs = [
    gnutls
    zlib
    openssl
  ];

  meta = {
    description = "Reliable logging library";
    homepage = "https://www.librelp.com/";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
