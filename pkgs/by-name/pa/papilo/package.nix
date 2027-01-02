{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  boost,
  onetbb,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "papilo";
  version = "3.0.3";

  src = fetchFromGitHub {
    owner = "scipopt";
    repo = "papilo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9VFXjYxYGbjtNaoIXFw5WhpUnDe2XVFMHpkw5H69CI8=";
  };

  # skip SEGFAULT tests
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace test/CMakeLists.txt \
      --replace-fail '"matrix-buffer"' "" \
      --replace-fail '"vector-comparisons"' "" \
      --replace-fail '"matrix-comparisons"' "" \
      --replace-fail '"presolve-activity-is-updated-correctly-huge-values"' "" \
      --replace-fail '"problem-comparisons"' "" \
      --replace-fail "Boost_IOSTREAMS_FOUND" "FALSE"
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    boost
    onetbb
  ];

  propagatedBuildInputs = [ onetbb ];

  strictDeps = true;

  doCheck = true;

  meta = {
    homepage = "https://scipopt.org/";
    description = "Parallel Presolve for Integer and Linear Optimization";
    license = lib.licenses.asl20;
    mainProgram = "papilo";
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };
})
