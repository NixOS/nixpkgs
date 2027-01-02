{
  lib,
  stdenv,
  fetchFromGitHub,
  buildPythonPackage,

  # build-system
  flit-core,

  # dependencies
  numpy,

  # tests
  pytestCheckHook,
  imageio,
  glfw,
  trio,
  wgpu,
}:
buildPythonPackage (finalAttrs: {
  pname = "rendercanvas";
  version = "3.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pygfx";
    repo = "rendercanvas";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HebP5V5wXQK3laWOQtdgatRA+JJH3XlDOBBgJhTZSL0=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail \
        'flit_core >=3.2,<4' \
        'flit_core >=3.2'
  '';

  env = {
    # This relaxes the timing assertions thus making the tests less flaky
    CI = "1";
  };

  build-system = [ flit-core ];

  dependencies = [ numpy ];

  pythonImportsCheck = [ "rendercanvas" ];

  nativeCheckInputs = [
    pytestCheckHook
    glfw
    imageio
    numpy
    trio
    # break circular dependency cycle
    (wgpu.overrideAttrs { doInstallCheck = false; })
  ];

  # rendercanvas/__pyinstaller - ModuleNotFoundError: No module named 'PyInstaller'
  preCheck = ''
    rm -r rendercanvas/__pyinstaller
  '';

  disabledTests = [
    # Require simplejpeg, which is not packaged in nixpkgs
    "test_encode_array"
    "test_encode_jpeg"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # AssertionError: assert is_lavapipe
    "test_that_we_are_on_lavapipe"
  ];

  meta = {
    description = "One canvas API, multiple backends";
    homepage = "https://github.com/pygfx/rendercanvas";
    changelog = "https://github.com/pygfx/rendercanvas/releases/tag/${finalAttrs.src.tag}";
    platforms = lib.platforms.all;
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.bengsparks ];
  };
})
