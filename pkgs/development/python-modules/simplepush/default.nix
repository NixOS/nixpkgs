{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  cryptography,
  pynacl,
  websockets,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "simplepush";
  version = "3.9.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "simplepush";
    repo = "simplepush-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-C7cOL4VPfMCfPfbKgqrGKo2mAZzLT+nB55i77J4k1LI=";
  };

  build-system = [ hatchling ];

  dependencies = [
    websockets
  ];

  optional-dependencies = {
    crypto = [ pynacl ];
    legacy = [ cryptography ];
  };

  nativeCheckInputs = [
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "simplepush" ];

  meta = {
    description = "Module to send push notifications via Simplepush";
    homepage = "https://github.com/simplepush/simplepush-python";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
