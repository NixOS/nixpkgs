{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  clang-tools,
  cmake,
  cython,
  hatch-fancy-pypi-readme,
  ninja,
  scikit-build-core,
  numpy,
  hypothesis,
  pandas,
  pytestCheckHook,
  rapidfuzz-cpp,
  taskflow,
}:

buildPythonPackage (finalAttrs: {
  pname = "rapidfuzz";
  version = "4.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "rapidfuzz";
    repo = "RapidFuzz";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZofIos5Zy6STKgcLNpb5DQGFxTYG1SKF5xWwkGgEZM8=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "Cython >=3.1.6, <3.4.0" "Cython >=3.1.6"
  '';

  build-system = [
    cmake
    cython
    hatch-fancy-pypi-readme
    ninja
    scikit-build-core
  ]
  ++ lib.optionals stdenv.cc.isClang [
    clang-tools # provides wrapped clang-scan-deps
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    rapidfuzz-cpp
    taskflow
  ];

  env.RAPIDFUZZ_BUILD_EXTENSION = 1;

  optional-dependencies = {
    all = [ numpy ];
  };

  preCheck = ''
    export RAPIDFUZZ_IMPLEMENTATION=cpp
  '';

  nativeCheckInputs = [
    hypothesis
    pandas
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "rapidfuzz.distance"
    "rapidfuzz.fuzz"
    "rapidfuzz.process"
    "rapidfuzz.utils"
  ];

  meta = {
    description = "Rapid fuzzy string matching";
    homepage = "https://github.com/rapidfuzz/RapidFuzz";
    changelog = "https://github.com/rapidfuzz/RapidFuzz/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
