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
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "rsyslog";
    repo = "librelp";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-Tlts+6Q9qMe1c1Xc1ezONPOkgUnLaZi6W48MqNqJzX8=";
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
