{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  pydantic,
  typing-extensions,
  typing-inspection,
}:

buildPythonPackage (finalAttrs: {
  pname = "cadwyn-core";
  version = "9.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zmievsa";
    repo = "cadwyn";
    tag = finalAttrs.version;
    hash = "sha256-DusxOHl/sNdmH6/bh5qYzKvGVzH4oNjing+8HR3G7kM=";
  };

  sourceRoot = "${finalAttrs.src.name}/cadwyn-core";

  build-system = [ hatchling ];

  dependencies = [
    pydantic
    typing-extensions
    typing-inspection
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  # The tests assert that they import the installed package rather than the
  # source tree, so run them from outside the unpacked source.
  preCheck = ''
    cd "$NIX_BUILD_TOP"
  '';
  pytestFlags = [ "${finalAttrs.src.name}/cadwyn-core/tests" ];

  pythonImportsCheck = [ "cadwyn_core" ];

  meta = {
    description = "Cadwyn's Stripe-like API versioning without FastAPI";
    homepage = "https://github.com/zmievsa/cadwyn/tree/main/cadwyn-core";
    changelog = "https://github.com/zmievsa/cadwyn/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ taranarmo ];
  };
})
