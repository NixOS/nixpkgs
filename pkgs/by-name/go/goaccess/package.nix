{
  lib,
  stdenv,
  autoreconfHook,
  fetchFromGitHub,
  gettext,
  libmaxminddb,
  ncurses,
  openssl,
  zlib,
  withGeolocation ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "goaccess";
  version = "1.13.1";

  src = fetchFromGitHub {
    owner = "allinurl";
    repo = "goaccess";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s88zi/HFc25dXXP9zcX+jE4PRlS+L0clpyT+2o3zh7I=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    ncurses
    openssl
    zlib
  ]
  ++ lib.optionals withGeolocation [ libmaxminddb ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ gettext ];

  configureFlags = [
    "--enable-utf8"
    "--with-openssl"
    "--with-zlib"
  ]
  ++ lib.optionals withGeolocation [ "--enable-geoip=mmdb" ];

  env.NIX_CFLAGS_COMPILE = toString (
    lib.optionals stdenv.hostPlatform.isDarwin [
      "-DHOST_NAME_MAX=_POSIX_HOST_NAME_MAX"
    ]
  );

  meta = {
    description = "Real-time web log analyzer and interactive viewer that runs in a terminal in *nix systems";
    homepage = "https://goaccess.io";
    changelog = "https://github.com/allinurl/goaccess/raw/v${finalAttrs.version}/ChangeLog";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      ederoyd46
      luochen1990
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "goaccess";
  };
})
