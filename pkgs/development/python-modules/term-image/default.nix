{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pillow,
  requests,
  urwid,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "term-image";
  version = "0.7.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AnonymouX47";
    repo = "term-image";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G6e3/3s0YMaWPC4kVPTzkTJpq0laEheRPuypEJBbg+w=";
  };

  # Override the overly strict `tool.pytest.ini_options.filterwarnings`
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"error"' '#"error"'
  '';

  build-system = [ setuptools ];

  dependencies = [
    requests
    pillow
  ];

  optional-dependencies = {
    urwid = [ urwid ];
  };

  pythonRelaxDeps = [ "pillow" ];

  nativeCheckInputs = [
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTestPaths = [
    # test_url needs online access
    "tests/test_image/test_url.py"
  ];

  pythonImportsCheck = [ "term_image" ];

  meta = {
    description = "Display images in the terminal with python";
    homepage = "https://github.com/AnonymouX47/term-image";
    changelog = "https://github.com/AnonymouX47/term-image/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ liff ];
  };
})
