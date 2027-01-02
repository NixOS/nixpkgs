{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,

  # build-system
  uv-build,

  # dependencies
  httpx2,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "ultralytics-platform";
  version = "0.2.28";
  pyproject = true;

  disabled = pythonOlder "3.11";

  src = fetchFromGitHub {
    owner = "ultralytics";
    repo = "sdk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gMvq8RQMCvPw7LP7M9/+8Q3cxt/AWsD9gmwIiPw/vcs=";
  };

  postPatch = ''
    substituteInPlace sdk/python/pyproject.toml \
      --replace-fail "uv_build>=0.12.3,<0.13" "uv_build"
    pushd sdk/python
  '';

  build-system = [ uv-build ];

  dependencies = [ httpx2 ];

  pythonImportsCheck = [ "ultralytics_platform" ];

  preCheck = ''
    popd
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Typed Python SDK for the Ultralytics Platform API";
    homepage = "https://github.com/ultralytics/sdk";
    changelog = "https://github.com/ultralytics/sdk/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ attila ];
    mainProgram = "ul";
  };
})
