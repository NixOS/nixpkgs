{
  lib,

  fetchFromGitHub,
  stdenv,

  cmake,
  jrl-cmakemodules,

  withDoc ? stdenv.hostPlatform == stdenv.buildPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "example-robot-data";
  version = "6.0.0";

  src = fetchFromGitHub {
    owner = "Gepetto";
    repo = "example-robot-data";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6YVq++dOuyphEGrK/Oi+EIY7imTAw56b3pJCvyrRK8E=";
  };

  outputs = [
    "out"
  ]
  ++ lib.optional withDoc "doc";

  strictDeps = true;

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsNativeBuildInputs;

  buildInputs = [
    jrl-cmakemodules
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_PYTHON_INTERFACE" false)
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsCmakeFlags;

  doCheck = true;

  meta = {
    description = "Set of robot URDFs for benchmarking and developed examples";
    homepage = "https://github.com/Gepetto/example-robot-data";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      nim65s
      wegank
    ];
    platforms = lib.platforms.unix;
  };
})
