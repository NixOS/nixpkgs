{
  lib,
  stdenv,
  fetchgit,
  autoreconfHook,
  pkg-config,
  curl,
  gnunet,
  jansson,
  libgcrypt,
  libmicrohttpd,
  libsodium,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "taler-twister";
  version = "1.0.0";

  src = fetchgit {
    url = "https://git-www.taler.net/twister.git";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ir+kU9bCWwhqR88hmNHB5cm1DXOQowI5y6GdhWpX/L0=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    curl
    gnunet
    jansson
    libgcrypt
    libmicrohttpd
    libsodium
  ];

  # Paths of curl-config and libgcrypt-config, which strictDeps keeps off PATH
  configureFlags = [
    "--with-libcurl=${lib.getDev curl}"
    "--with-libgcrypt-prefix=${lib.getDev libgcrypt}"
  ];

  doInstallCheck = true;

  meta = {
    homepage = "https://git-www.taler.net/twister.git";
    description = "Fault injector for HTTP traffic";
    teams = with lib.teams; [ ngi ];
    maintainers = [ ];
    license = lib.licenses.agpl3Plus;
    mainProgram = "twister";
    platforms = lib.platforms.linux;
  };
})
