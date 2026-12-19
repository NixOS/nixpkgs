{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  flit-core,

  # dependencies
  meteorjson,

  # tests
  pytestCheckHook,

  # for passthru.tests
  falcon,
  fastapi,
  gradio,
  mashumaro,
  ufolib2,
}:

buildPythonPackage (finalAttrs: {
  pname = "orjson";
  inherit (meteorjson) version;
  pyproject = true;

  src = fetchFromGitHub {
    owner = "conda-forge";
    repo = "orjson-feedstock";
    # https://github.com/conda-forge/orjson-feedstock/pull/1
    rev = "51622bfa44eb4ee01cab2403ca89cf4a498330c7";
    hash = "sha256-5v/EDgETeUu7077eUUPn6K3MEx+UWNPdxeJuL5vE7FA=";
  };

  sourceRoot = "${finalAttrs.src.name}/recipe/orjson-shim";

  postPatch = ''
    ls -al
    substituteInPlace pyproject.toml \
      --replace-fail 'flit_core>=3.4,<4' flit_core
  '';

  build-system = [ flit-core ];

  dependencies = [ meteorjson ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  enabledTestPaths = [
    "../test_orjson_alias.py"
    "../test_security_fixes.py"
  ];

  pythonImportsCheck = [ "orjson" ];

  passthru.tests = {
    inherit
      falcon
      fastapi
      gradio
      mashumaro
      ufolib2
      ;
  };

  meta = {
    description = "Alias that makes `import orjson` load meteorjson";
    license = lib.licenses.mpl20;
    inherit (meteorjson.meta) changelog homepage maintainers;
  };
})
