{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  gymnasium,
  numpy,

  # tests
  ale-py,
  dm-control,
  gym,
  imageio,
  pettingzoo,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "shimmy";
  version = "2.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Farama-Foundation";
    repo = "Shimmy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wpsF9hBFW3Vk4moVvpg8IRo1AV8OWOF3osxRymPHJUM=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    gymnasium
    numpy
  ];

  pythonImportsCheck = [ "shimmy" ];

  nativeCheckInputs = [
    ale-py
    dm-control
    gym
    imageio
    pettingzoo
    pytestCheckHook
  ];

  disabledTestPaths = [
    # Requires unpackaged labmaze
    "tests/test_dm_control_multi_agent.py"

    # Requires unpackaged pyspiel
    "tests/test_openspiel.py"
  ];

  disabledTests = [
    # dm_control tests crash (RuntimeError: std::exception) or hang in the sandbox
    "test_check_env"
    "test_render_height_widths"
    "test_rendering_camera_id"
    "test_rendering_depth"
    "test_rendering_multiple_cameras"
    "test_seeding"
  ];

  meta = {
    changelog = "https://github.com/Farama-Foundation/Shimmy/releases/tag/${finalAttrs.src.tag}";
    description = "API conversion tool for popular external reinforcement learning environments";
    homepage = "https://github.com/Farama-Foundation/Shimmy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
