{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  libiconv,
  pytestCheckHook,
  pytest-asyncio,
  pkg-config,
  aws-lc,
  zstd-c,
}:

buildPythonPackage (finalAttrs: {
  pname = "primp";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "deedy5";
    repo = "primp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5vzI2BrYKHq6s/cG3KqLgZgBJuiCYDPNQyf3WM/+zaw=";
  };

  buildAndTestSubdir = "crates/primp-python";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-Rfe7diYEUy2unWj0v/tVOr9uLMzVXIejEsK3CcXhLQQ=";
  };

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd-c
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
  ];
  # pytest runs from the source root but asyncio_mode=auto is configured in
  # crates/primp-python/pyproject.toml, which pytest doesn't pick up from there
  pytestFlags = [
    "--override-ini=asyncio_mode=auto"
  ];

  disabledTestPaths = [
    "crates/primp-python/tests/test_impersonate.py"
    "crates/primp-python/tests/test_header_order.py"
  ];

  # Tests crash with Abort trap: 6 on Darwin due to tokio runtime
  # initialization in PyInit_pyo3_async_runtimes being blocked by the sandbox.
  doCheck = !stdenv.hostPlatform.isDarwin;

  pythonImportsCheck = [ "primp" ];

  meta = {
    changelog = "https://github.com/deedy5/primp/releases/tag/${finalAttrs.src.tag}";
    description = " HTTP client that can impersonate web browsers";
    homepage = "https://github.com/deedy5/primp";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drawbu ];
  };
})
