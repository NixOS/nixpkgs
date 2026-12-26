{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  bashNonInteractive,
  bison,
  flex,
  gfortran,
  blas,
  bzip2,
  fftw,
  lapack,
  libxml2,
  protobuf_21,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qdng";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "quantum-dynamics-ng";
    repo = "QDng";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SK1sutYXlhgZffl/bJb/iRTGOVNYcnnfsSQPbiS3b50=";
  };

  outputs = [
    "out"
    "dev"
  ];

  configureFlags = [
    "--enable-openmp"
    "--disable-gccopt"
    "LIBXML2_CONFIG=${lib.getExe' (lib.getDev libxml2) "xml2-config"}"
  ];

  enableParallelBuilding = true;

  # Remove static library leftovers
  postInstall = ''
    rm -r $out/lib
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    bison
    flex
    gfortran
    protobuf_21 # protoc
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of qdng_cmdsrv and xml2simple
    blas
    bzip2
    fftw
    lapack
    libxml2
    protobuf_21
    zlib
  ];

  meta = {
    description = "Molecular wavepacket dynamics package";
    homepage = "https://github.com/quantum-dynamics-ng/QDng";
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.markuskowa ];
    license = lib.licenses.gpl3Only;
  };
})
