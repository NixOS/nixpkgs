{
  lib,
  python3,
  fetchFromGitHub,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "koodousfinder";
  version = "0.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "HuntDownProject";
    repo = "KoodousFinder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u7NHwscBs4eLxzTJI6sV5PLhV2p2hR6B/RTOKgPzGT8=";
  };

  pythonRelaxDeps = [ "keyring" ];

  build-system = with python3.pkgs; [ poetry-core ];

  dependencies = with python3.pkgs; [
    keyring
    pydantic
    requests
    stix2
  ];

  # Project has no tests, re-check with next release
  doCheck = false;

  pythonImportsCheck = [ "koodousfinder" ];

  meta = {
    description = "Tool that allows users to search for and analyze Android apps";
    homepage = "https://github.com/HuntDownProject/KoodousFinder";
    changelog = "https://github.com/HuntDownProject/KoodousFinder/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "koodousfinder";
  };
})
