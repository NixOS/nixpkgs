{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  llm,
  llm-openai-via-codex,
  openai,
  pytestCheckHook,
  writableTmpDirAsHomeHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "llm-openai-via-codex";
  version = "0.1a0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "simonw";
    repo = "llm-openai-via-codex";
    tag = finalAttrs.version;
    hash = "sha256-kYQXwmP0SdD/Pch+KMq//RwG+EdKpcdzZDPWW+XmNWI=";
  };

  build-system = [ setuptools ];

  dependencies = [
    llm
    openai
  ];

  nativeCheckInputs = [
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  pythonImportsCheck = [ "llm_openai_via_codex" ];

  passthru.tests = llm.mkPluginTest llm-openai-via-codex;

  meta = {
    description = "Access OpenAI models via a Codex subscription from LLM";
    homepage = "https://github.com/simonw/llm-openai-via-codex";
    changelog = "https://github.com/simonw/llm-openai-via-codex/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dwt ];
  };
})
