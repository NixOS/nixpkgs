{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "codefind";
  version = "0.1.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "breuleux";
    repo = "codefind";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4FJmenKJ9d4XD5nIIywkdLUnGGbco71r/UIuSxBITvM=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "codefind" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Find code objects and their referents";
    homepage = "https://github.com/breuleux/codefind";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
