{
  lib,
  fetchFromGitHub,
  nix-update-script,
  python3Packages,
  versionCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "qertain";
  version = "0.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kbpranay";
    repo = "qertain";
    tag = "v${finalAttrs.version}";
    hash = "sha256-omBwwxaasAZt9hv/h9e3asYMoKq8e5E+F6sFcgXM+2I=";
  };

  build-system = with python3Packages; [ setuptools ];

  optional-dependencies = with python3Packages; {
    mcp = [ mcp ];
  };

  nativeCheckInputs =
    with python3Packages;
    [
      pytestCheckHook
    ]
    ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  nativeInstallCheckInputs = [ versionCheckHook ];

  pythonImportsCheck = [ "qertain" ];

  doInstallCheck = true;

  disabledTests = [
    # Test requires network access
    "test_mcp_tools_are_registered"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to check whether a TLS endpoint uses post-quantum key exchange";
    homepage = "https://github.com/kbpranay/qertain";
    changelog = "https://github.com/kbpranay/qertain/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "qertain";
  };
})
