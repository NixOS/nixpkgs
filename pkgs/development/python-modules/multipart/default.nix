{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core_3,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "multipart";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "defnull";
    repo = "multipart";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9aHAcuOTDdkK6cXg9uOhm3rvEi14hnain6F3crEv6JM=";
  };

  build-system = [ flit-core_3 ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "multipart" ];

  meta = {
    changelog = "https://github.com/defnull/multipart/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    description = "Parser for multipart/form-data";
    homepage = "https://github.com/defnull/multipart";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
