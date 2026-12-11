{
  aiofiles,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  lib,
  lxml,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  yarl,
}:

buildPythonPackage rec {
  pname = "aiowebdav2";
  version = "1.0.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jpbede";
    repo = "aiowebdav2";
    tag = "v${version}";
    hash = "sha256-nhQmbONNgvpjnVpRDrgMldlscmn9f/lkB+rlaY/NPpY=";
  };

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ hatchling ];

  dependencies = [
    aiohttp
    lxml
    yarl
  ];

  optional-dependencies = {
    filesystem = [ aiofiles ];
  };

  pythonImportsCheck = [ "aiowebdav2" ];

  nativeCheckInputs = [
    aiointercept
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
  ]
  ++ lib.concatAttrValues optional-dependencies;

  disabledTests = [
    # TypeError: 'async for' requires an object...
    "test_upload_iter"
  ];

  meta = {
    changelog = "https://github.com/jpbede/aiowebdav2/releases/tag/${src.tag}";
    description = "Async Python 3 client for WebDAV";
    homepage = "https://github.com/jpbede/aiowebdav2";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
