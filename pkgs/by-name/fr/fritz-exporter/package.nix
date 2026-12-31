{
  lib,
  python3Packages,
  fetchFromGitHub,
  versionCheckHook,
  fetchpatch,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "fritz-exporter";
  version = "4.1.0";
  pyproject = true;

  patches = [
    (fetchpatch {
      name = "Fix-prometheus-client-0.27.patch";
      url = "https://github.com/pdreker/fritz_exporter/commit/47b5d57894b95cf4769831b3c28497d2ec4b81de.patch";
      hash = "sha256-twtFTVkPoZi9yVLYgIVZ+cIhJvo8WpLIaVcAuM8bRII=";
    })
  ];

  src = fetchFromGitHub {
    owner = "pdreker";
    repo = "fritz_exporter";
    tag = "fritzexporter-v${finalAttrs.version}";
    hash = "sha256-zGWCaBT4QUBULeXo6+CXqMgktPwXoTj2V50LDOvm9+Q=";
  };

  postPatch = ''
    # don't test coverage
    sed -i "/^addopts/d" pyproject.toml
  '';

  pythonRelaxDeps = [ "defusedxml" ];

  build-system = with python3Packages; [ hatchling ];

  dependencies = with python3Packages; [
    prometheus-client
    fritzconnection
    pyyaml
    requests
    attrs
    defusedxml
  ];

  nativeCheckInputs = with python3Packages; [ pytestCheckHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # Required for tests
  __darwinAllowLocalNetworking = true;

  meta = {
    changelog = "https://github.com/pdreker/fritz_exporter/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Prometheus exporter for Fritz!Box home routers";
    homepage = "https://github.com/pdreker/fritz_exporter";
    license = lib.licenses.asl20;
    mainProgram = "fritzexporter";
    maintainers = with lib.maintainers; [ marie ];
  };
})
