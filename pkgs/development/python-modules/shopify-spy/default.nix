{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  certifi,
  curl-cffi,
  defusedxml,
  platformdirs,
  protego,
  pydantic,
  pyyaml,
  rich,
  typer,

  # optional-dependencies
  xlsxwriter,

  # tests
  openpyxl,
  pytest-asyncio,
  pytestCheckHook,
  trustme,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "shopify-spy";
  version = "0.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ndgigliotti";
    repo = "shopify-spy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ss3BaX0cPP50BK4oEWqRAj0fIIQEYlm9CzIyeRqOk+g=";
  };

  build-system = [ hatchling ];

  dependencies = [
    certifi
    curl-cffi
    defusedxml
    platformdirs
    protego
    pydantic
    pyyaml
    rich
    typer
  ];

  optional-dependencies = {
    excel = [ xlsxwriter ];
  };

  nativeCheckInputs = [
    openpyxl
    pytest-asyncio
    pytestCheckHook
    trustme
    writableTmpDirAsHomeHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTestMarks = [
    # Calls real stores
    "integration"
    # Runs the CLI against local servers with tight timeouts
    "e2e"
  ];

  # Tests that start a local HTTP server fail in the Darwin sandbox without this
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "shopify_spy" ];

  meta = {
    description = "Python library and CLI to scrape product data, images, and collections from Shopify, WooCommerce, Magento, BigCommerce, Squarespace and other stores";
    homepage = "https://github.com/ndgigliotti/shopify-spy";
    changelog = "https://github.com/ndgigliotti/shopify-spy/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ndgigliotti ];
    mainProgram = "shopify-spy";
  };
})
