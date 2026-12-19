{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  uv-build,
  mdformat,
  mdit-py-plugins,
  pytestCheckHook,
  pytest-timeout,
  hypothesis,
}:

buildPythonPackage (finalAttrs: {
  pname = "mdformat-gfm-alerts";
  version = "2.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "KyleKing";
    repo = "mdformat-gfm-alerts";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o8cl0yBugYSRClP36OvZEsLSOb0n8fHriNbqJmBVzDo=";
  };

  build-system = [ uv-build ];

  dependencies = [
    mdformat
    mdit-py-plugins
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-timeout
    hypothesis
  ];

  pythonImportsCheck = [ "mdformat_gfm_alerts" ];

  meta = {
    description = "Format 'GitHub Markdown Alerts', which use blockquotes to render admonitions";
    homepage = "https://github.com/KyleKing/mdformat-gfm-alerts";
    changelog = "https://github.com/KyleKing/mdformat-gfm-alerts/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})
