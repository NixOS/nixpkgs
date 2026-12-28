{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gnum4,
  writableTmpDirAsHomeHook,
  removeReferencesTo,
  useJit ? !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64),
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "suitesparse-graphblas";
  version = "10.5.3";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "DrTimothyAldenDavis";
    repo = "GraphBLAS";
    rev = "v${finalAttrs.version}";
    hash = "sha256-s59DgzCCCfuBpiyW1MuHYdjLvdEj8AQfPrdz6LxeCKc=";
  };

  nativeBuildInputs = [
    cmake
    gnum4
    writableTmpDirAsHomeHook
  ]
  ++ lib.optional (!useJit) removeReferencesTo;

  postFixup = lib.optionalString (!useJit) ''
    remove-references-to -t ${stdenv.cc} $out/lib/libgraphblas${stdenv.hostPlatform.extensions.sharedLibrary}.${finalAttrs.version}
  '';

  disallowedReferences = lib.optional (!useJit) stdenv.cc;
  cmakeFlags = [
    (lib.cmakeBool "GRAPHBLAS_USE_JIT" useJit)
  ];

  meta = {
    description = "Graph algorithms in the language of linear algebra";
    homepage = "https://people.engr.tamu.edu/davis/GraphBLAS.html";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = with lib.platforms; unix;
  };
})
