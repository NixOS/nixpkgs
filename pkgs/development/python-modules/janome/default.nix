{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  psutil,
  pytestCheckHook,
  nix-update-script,
}:
buildPythonPackage (finalAttrs: {
  pname = "janome";
  version = "0.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mocobeta";
    repo = "janome";
    tag = finalAttrs.version;
    hash = "sha256-c7+7OjNcMfhYjn9WAPPDKVL2BH/xV6EL2yXVWc/Sn5Q=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [
    pytestCheckHook
    psutil
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Japanese morphological analysis engine written in pure Python";
    homepage = "https://github.com/mocobeta/janome";
    changelog = "https://github.com/mocobeta/janome/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ alfarel ];
  };
})
