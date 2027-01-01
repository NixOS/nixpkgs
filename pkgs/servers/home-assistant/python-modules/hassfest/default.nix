{
  buildPythonPackage,
  home-assistant,
  lib,

  # build-system
  setuptools,

  # dependencies
  ruff,

  # tests
  pytestCheckHook,
}:

buildPythonPackage {
  pname = "hassfest";
  pyproject = true;

  inherit (home-assistant) version src;

  sourceRoot = "${home-assistant.src.name}/packages/hassfest";

  postPatch = ''
    substituteInPlace hassfest/serializer.py\
      --replace-fail 'sys.executable, "-m", "ruff"' '"${lib.getExe ruff}"'
  '';

  build-system = [ setuptools ];

  pythonRemoveDeps = [ "ruff" ];

  pythonImportsCheck = [ "hassfest" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = home-assistant.meta // {
    description = "Validate Home Asisstant integrations";
  };
}
