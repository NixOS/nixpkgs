{
  lib,
  cmake,
  ninja,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  cffi,
  sniffio,
  pytestCheckHook,
  trio,
  pytest-trio,
  pytest-asyncio,
}:
let
  nng = fetchFromGitHub {
    owner = "nanomsg";
    repo = "nng";
    tag = "v1.11";
    hash = "sha256-yH/iK/DuVff2qby/wk6jJ9Tsmxrl9eMrb9bOxCzvmdA=";
  };

  mbedtls = fetchFromGitHub {
    owner = "Mbed-TLS";
    repo = "mbedtls";
    # Upstream pins v3.6.3.1, which doesn't build with GCC 16; this is the
    # same LTS branch, at the patch release nixpkgs' own mbedtls is at.
    tag = "v3.6.7";
    hash = "sha256-t1ZPeFA3ftKaEIaXQ7RXZEsiOAYK4KSSm55SFr9g17A=";
  };

in
buildPythonPackage (finalAttrs: {
  pname = "pynng";
  version = "0.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "codypiersall";
    repo = "pynng";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TX0MmMDuf2r+ZGFvXxC7PZKHC+ud/1f9/DWHFx/Rof0=";
  };

  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  nativeBuildInputs = [
    cmake
    ninja
  ];

  build-system = [
    setuptools
    setuptools-scm
  ];

  # Upstream pins setuptools only to keep the deprecated license field
  # working on Python 3.8.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"setuptools==75.3.2",' '"setuptools",'
  '';

  preBuild = ''
    cp -r ${mbedtls} mbedtls
    chmod -R +w mbedtls
    cp -r ${nng} nng
    chmod -R +w nng
  '';

  dontUseCmakeConfigure = true;

  dependencies = [
    cffi
    sniffio
    trio
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-trio
    pytest-asyncio
  ];

  # The source tree shadows the installed package, which alone has the
  # compiled _nng module the tests import.
  preCheck = ''
    rm -r pynng
  '';
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "pynng" ];

  meta = {
    description = "Python bindings for Nanomsg Next Generation";
    homepage = "https://github.com/codypiersall/pynng";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ afermg ];
    platforms = lib.platforms.all;
  };
})
