{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,
  uv-dynamic-versioning,

  # dependencies
  genai-prices,
  httpx2,
  pydantic-ai-slim,
}:

# Update together with pydantic-ai-slim
# nixpkgs-update: no auto update

buildPythonPackage (finalAttrs: {
  pname = "pydantic-ai-harness";
  version = "2.79.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pydantic";
    repo = "pydantic-ai";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9jT5u578KtoSGH86VR41V4AYjPrcFUDmeBsTs+5H8qA=";
  };

  sourceRoot = "${finalAttrs.src.name}/src/pydantic_ai_harness";

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    genai-prices
    httpx2
    pydantic-ai-slim
  ];

  pythonImportsCheck = [ "pydantic_ai_harness" ];

  meta = {
    description = "The official capability library and harness for Pydantic AI";
    homepage = "https://github.com/pydantic/pydantic-ai/tree/main/src/pydantic_ai_harness";
    changelog = "https://github.com/pydantic/pydantic-ai/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gaelj ];
  };
})
