{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  openssl,
  libogg,
  libopus,
  fetchpatch,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "opusfile";
  version = "0.12";
  src = fetchurl {
    url = "https://downloads.xiph.org/releases/opus/opusfile-${finalAttrs.version}.tar.gz";
    hash = "sha256-EY2GAcEt1qRPUkI+aMqQg8yfK/5y2nqMGssiqArjVQs=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    openssl
    libogg
  ];
  propagatedBuildInputs = [ libopus ];
  outputs = [
    "out"
    "dev"
  ];
  patches = [
    ./include-multistream.patch
    (fetchpatch {
      name = "CVE-2022-47021.patch";
      url = "https://github.com/xiph/opusfile/commit/0a4cd796df5b030cb866f3f4a5e41a4b92caddf5.patch";
      hash = "sha256-XThI/ys5caB+OncFVfxm5IsvQPy1MbLQKwIlYjPvTJQ=";
    })
  ]
  # fixes problem with openssl 1.1 dependency
  # see https://github.com/xiph/opusfile/issues/13
  ++ lib.optionals stdenv.hostPlatform.isWindows [ ./disable-cert-store.patch ];
  configureFlags = [ "--disable-examples" ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "High-level API for decoding and seeking in .opus files";
    homepage = "https://www.opus-codec.org/";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ taeer ];
    pkgConfigModules = [
      "opusfile"
      "opusurl"
    ];
  };
})
