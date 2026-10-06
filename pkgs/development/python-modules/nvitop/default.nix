{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  versionCheckHook,

  # build-system
  setuptools,

  # dependencies
  nvidia-ml-py,
  psutil,
}:

buildPythonPackage (finalAttrs: {
  pname = "nvitop";
  version = "1.7.2";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "XuehaiPan";
    repo = "nvitop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Lwtp9VLLk+7hz9o3RBpKhdazacxsWBqkv30k7Fwxdoo=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [ "nvidia-ml-py" ];

  dependencies = [
    psutil
    nvidia-ml-py
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  pythonImportsCheck = [ "nvitop" ];

  meta = {
    description = "Interactive NVIDIA-GPU process viewer, the one-stop solution for GPU process management";
    homepage = "https://github.com/XuehaiPan/nvitop";
    changelog = "https://github.com/XuehaiPan/nvitop/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3;
    mainProgram = "nvitop";
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = with lib.platforms; linux;
  };
})
