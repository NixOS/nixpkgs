{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  construct,
  hypothesis,
  pytest-asyncio,
  pytestCheckHook,
  syrupy,
}:

buildPythonPackage rec {
  pname = "amshan";
  version = "2.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "toreamun";
    repo = "amshan";
    rev = version;
    hash = "sha256-TuIhTQNwut0UQ/uBY0W32SeXkD0DD7Q2Cy8a0HtZ0UQ=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    construct
  ];

  nativeCheckInputs = [
    hypothesis
    pytest-asyncio
    pytestCheckHook
    syrupy
  ];

  pythonImportsCheck = [ "han" ];

  # 2021.12.1 is an older version
  passthru.skipBulkUpdate = true;

  meta = {
    description = "Decode smart power meter data stream of Cosem HDLC frames used by MBUS";
    longDescription = ''
      The package has special support of formats for Aidon, Kaifa and Kamstrup
      meters used in Norway and Sweden (AMS HAN).
    '';
    homepage = "https://github.com/toreamun/amshan";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bjornfor ];
  };
}
