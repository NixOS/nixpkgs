{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,

  # build-system
  hatchling,
  hatch-vcs,

  # dependencies
  ruff,
  tomlkit,
  uv,

  # tests
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastapi-vue-setup";
  version = "1.8.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "LeoVasanko";
    repo = "fastapi-vue-setup";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ekQTDiVwEygMX1Il4KmKZd/ieOpnlIc6Z2vvNWnleBo=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [ tomlkit ];

  pythonRemoveDeps = [ "ruff" ];

  # Prefer user's own uv and ruff for compat with their devenv; fallback to ours
  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ruff
      uv
    ])
  ];

  pythonImportsCheck = [ "fastapi_vue_setup" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  meta = {
    description = "Tool for creating and updating full-stack FastAPI and Vue projects";
    homepage = "https://vasanko.com/coders/fullstack";
    license = lib.licenses.publicDomain;
    maintainers = with lib.maintainers; [ LeoVasanko ];
    mainProgram = "fastapi-vue-setup";
  };
})
