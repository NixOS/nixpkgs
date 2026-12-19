{
  autoreconfHook,
  classpath-bootstrap,
  fetchurl,
  fetchGuixPatch,
  jikes,
  lib,
  libffi,
  stdenv,
  strip-nondeterminism,
  zip,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "jamvm";
  version = "1.5.1";
  __structuredAttrs = true;

  src = fetchurl {
    url = "mirror://sourceforge/jamvm/jamvm/JamVM%20${finalAttrs.version}/jamvm-${finalAttrs.version}.tar.gz";
    sha256 = "06lhi03l3b0h48pc7x58bk9my2nrcf1flpmglvys3wyad6yraf36";
  };

  patches = [
    ./0001-jamvm-fix-off-by-one.patch
    (fetchGuixPatch "jamvm-1.5.1-aarch64-support.patch" "15vnxq9kzg73l428q12f5v2w5bcaazcqljx47xwi5863c84qg3lc")
    (fetchGuixPatch "jamvm-1.5.1-armv7-support.patch" "1iw6fazr7mx7vl9p6f64l08bjlwpcrbkz6klbwl1fj90d7r3a2bf")
  ];

  postPatch = ''
    # Opaque classes
    rm -v lib/classes.zip
  '';

  postFixup = ''
    # `zip -r` during records file modification time, so we need to strip
    strip-nondeterminism $out/share/jamvm/classes.zip
  '';

  nativeBuildInputs = [
    strip-nondeterminism
    jikes
    zip
  ]
  ++ lib.optional stdenv.hostPlatform.isAarch64 autoreconfHook;
  buildInputs = [
    classpath-bootstrap
    libffi
    zlib
  ];

  env.NIX_CFLAGS_COMPILE = ''
    -Wno-error=implicit-function-declaration
    -Wno-error=incompatible-pointer-types
  '';

  configureFlags = [
    "--with-classpath-install-dir=${classpath-bootstrap}"
    "--disable-int-caching"
    "--enable-runtime-reloc-checks"
    "--enable-ffi"
  ];

  meta = {
    description = "Small Java Virtual Machine";
    homepage = "https://jamvm.sourceforge.net/";
    maintainers = [ ];
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "jamvm";
  };
})
