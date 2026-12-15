{
  lib,
  buildPythonPackage,
  comrak,
  docutils,
  fetchPypi,
  nh3,
  pygments,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "readme-renderer";
  version = "46.0";
  pyproject = true;

  src = fetchPypi {
    pname = "readme_renderer";
    inherit (finalAttrs) version;
    hash = "sha256-rz6WSRT2MQoz/2e3KkvdlAvtjXw73s0tFPQO3yhL/pA=";
  };

  postPatch = ''
    # fail hard, if optional dependencies are missing
    substituteInPlace tests/test_cli.py \
      --replace-fail 'pytest.importorskip("comrak")' "import comrak"
  '';

  build-system = [ setuptools ];

  dependencies = [
    docutils
    nh3
    pygments
  ];

  optional-dependencies = {
    md = [ comrak ];
  };

  nativeCheckInputs = [
    pytestCheckHook
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "readme_renderer" ];

  meta = {
    description = "Python library for rendering readme descriptions";
    homepage = "https://github.com/pypa/readme_renderer";
    changelog = "https://github.com/pypa/readme_renderer/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
