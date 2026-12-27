{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pyyaml,
  jinja2,
}:

buildPythonPackage rec {
  pname = "hiyapyco";
  version = "0.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zerwes";
    repo = "hiyapyco";
    tag = "release-${version}";
    hash = "sha256-BVG16r9q6/EELCXMZ669RQ7mcaKznxvm4GZToIIkQ44=";
  };

  nativeBuildInputs = [ setuptools ];

  propagatedBuildInputs = [
    pyyaml
    jinja2
  ];

  checkPhase = ''
    runHook preCheck

    set -e
    find test -name 'test_*.py' -exec python {} \;

    runHook postCheck
  '';

  pythonImportsCheck = [ "hiyapyco" ];

  meta = {
    description = "Python library allowing hierarchical overlay of config files in YAML syntax";
    homepage = "https://github.com/zerwes/hiyapyco";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ veehaitch ];
  };
}
