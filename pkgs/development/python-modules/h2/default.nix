{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  setuptools,
  hpack,
  hyperframe,
  pytestCheckHook,
  hypothesis,
}:

buildPythonPackage rec {
  pname = "h2";
  version = "4.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "python-hyper";
    repo = "h2";
    tag = "v${version}";
    hash = "sha256-ezyvCgsMYfu4s9BH6K60sFflyw29NEN3rSlxAkDOdvs=";
  };

  patches = [
    (fetchpatch {
      name = "fix hyperframe-6.2-test-compatibility.patch";
      url = "https://github.com/python-hyper/h2/commit/2d42022a7d53116d7de25d23e70319c6b8436dc8.patch";
      excludes = [ "CHANGELOG.rst" ];
      hash = "sha256-c9fY5uqFU3OLfc1QUgo7RdI3g6XRyPoeU4RaZoPVOUw=";
    })
    (fetchpatch {
      name = "hyperframe-6.2-compat.patch";
      url = "https://github.com/python-hyper/h2/commit/68aa5916bb56a79bbda9fb4f6608715d253f73d1.patch";
      includes = [ "tests/test_basic_logic.py" ];
      hash = "sha256-4c2JGJAtbH2Xkcf4BDiPevVDIEzIjzpq1qSEfrqurk8=";
    })
  ];

  build-system = [ setuptools ];

  dependencies = [
    hpack
    hyperframe
  ];

  nativeCheckInputs = [
    pytestCheckHook
    hypothesis
  ];

  disabledTests = [
    # timing sensitive
    "test_changing_max_frame_size"
  ];

  pythonImportsCheck = [
    "h2.connection"
    "h2.config"
  ];

  meta = {
    changelog = "https://github.com/python-hyper/h2/blob/${src.tag}/CHANGELOG.rst";
    description = "HTTP/2 State-Machine based protocol implementation";
    homepage = "https://github.com/python-hyper/h2";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
