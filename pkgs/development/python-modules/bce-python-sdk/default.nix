{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  pycryptodome,
  six,
  crc32c,
}:

let
  version = "0.9.87";
in
buildPythonPackage {
  pname = "bce-python-sdk";
  inherit version;
  pyproject = true;

  src = fetchPypi {
    pname = "bce_python_sdk";
    inherit version;
    hash = "sha256-zkhhJEO4rIO3QeTIFHx64ckdqhWeU8RHZ5i+vyZ/ats=";
  };

  patches = [
    # From https://github.com/baidubce/bce-sdk-python/pull/15 . Upstream
    # doesn't seem to be responsive, the patch there doesn't apply cleanly on
    # this version, so a vendored patch was produced by running:
    #
    #   git show -- setup.py baidubce
    #
    # in the Git checkout of the PR above.
    ./no-future.patch
  ];

  build-system = [ setuptools ];

  dependencies = [
    pycryptodome
    six
    crc32c
  ];

  pythonImportsCheck = [ "baidubce" ];

  meta = {
    description = "Baidu Cloud Engine SDK for python";
    homepage = "https://github.com/baidubce/bce-sdk-python";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kyehn ];
  };
}
