{
  lib,
  buildDunePackage,
  fetchFromGitLab,
  clang,
  libclang,
  libllvm,
  flint,
  mpfr,
  pplite,
  qcheck-core,
  ocaml,
  menhir,
  apron,
  arg-complete,
  camlidl,
  yojson,
  zarith,
}:

buildDunePackage (finalAttrs: {
  pname = "mopsa";
  version = "1.2-unstable-2026-10-02";

  minimalOCamlVersion = "4.13";

  src = fetchFromGitLab {
    owner = "mopsa";
    repo = "mopsa-analyzer";
    rev = "f168a9c025738d4940cfb6a281dde258c871da73";
    hash = "sha256-g4clKiGt2jMQ6VuOENRfYk9WYTUFukITMVFnRDjScPE=";
  };

  nativeBuildInputs = [
    clang
    libllvm
    menhir
  ];

  buildInputs = [
    arg-complete
    camlidl
    mpfr
  ];

  propagatedBuildInputs = [
    apron
    flint
    libclang
    pplite
    yojson
    zarith
  ];

  checkInputs = [ qcheck-core ];

  postPatch = ''
    patchShebangs bin
  '';

  buildPhase = ''
    runHook preBuild
    dune build --profile release -p mopsa
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    dune install --profile release --prefix=$bin --libdir=$out/lib/ocaml/${ocaml.version}/site-lib
    runHook postInstall
  '';

  outputs = [
    "bin"
    "out"
  ];

  meta = {
    license = lib.licenses.lgpl3Plus;
    homepage = "https://mopsa.lip6.fr/";
    description = "Modular and Open Platform for Static Analysis using Abstract Interpretation";
    maintainers = [ lib.maintainers.vbgl ];
  };

})
