{
  lib,
  stdenv,
  fetchFromCodeberg,
  autoreconfHook,
  guile,
  libevent,
  pkg-config,
  texinfo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "guile-fibers";
  version = "2.0.2";

  src = fetchFromCodeberg {
    owner = "guile";
    repo = "fibers";
    rev = "v${finalAttrs.version}";
    hash = "sha256-+1xU6PummTMLNI6LglrThT3sQegJeZ/3pQRSAwj/5nU=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    guile
    pkg-config
    texinfo # for makeinfo
  ];

  buildInputs = [
    guile
    libevent
  ];

  makeFlags = [
    "GUILE_AUTO_COMPILE=0"
  ];

  guileImportsCheck = [ "fibers" ];

  meta = {
    homepage = "https://codeberg.org/guile/fibers";
    description = "Concurrent ML-like concurrency for Guile";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ ];
    platforms = guile.meta.platforms;
  };
})
