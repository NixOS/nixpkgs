{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  cleo,
  jmespath,
  json-flatten,
  rapidfuzz,
  rich,
  mcp,
  openapi-spec-validator,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "atom-tools";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AppThreat";
    repo = "atom-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pqRWZf3iMnTJDVskbt1d/whrFuGAGcfOWHY/LukkuGo=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cleo
    jmespath
    json-flatten
    rapidfuzz
    rich
  ];

  optional-dependencies = {
    mcp = [ mcp ];
  };

  nativeCheckInputs = [
    openapi-spec-validator
    pytestCheckHook
    versionCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.mcp;

  pythonImportsCheck = [ "atom_tools" ];

  meta = {
    description = "Collection of tools for post-processing AppThreat analysis ecosystem reports";
    homepage = "https://github.com/AppThreat/atom-tools";
    changelog = "https://github.com/AppThreat/atom-tools/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    mainProgram = "atom-tools";
  };
})
