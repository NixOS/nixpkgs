{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  hatchling,
}:

buildPythonPackage rec {
  pname = "magic-filter";
  version = "2.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aiogram";
    repo = "magic-filter";
    tag = "v${version}";
    hash = "sha256-frlIH8BM8tDaM/aygVsMfxdtogX+bUC+M2hn8Ew0BQA=";
  };

  postPatch = ''
    substituteInPlace magic_filter/__init__.py \
      --replace '"1"' '"${version}"'
  '';

  nativeBuildInputs = [ hatchling ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "magic_filter" ];

  meta = {
    description = "Magic filter based on dynamic attribute getter";
    homepage = "https://github.com/aiogram/magic-filter";
    changelog = "https://github.com/aiogram/magic-filter/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sikmir ];
  };
}
