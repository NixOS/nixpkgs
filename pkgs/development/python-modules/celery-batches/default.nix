{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  setuptools,
  celery,
}:

buildPythonPackage rec {
  pname = "celery-batches";
  version = "0.12.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "clokep";
    repo = "celery-batches";
    tag = "v${version}";
    hash = "sha256-6MjUhDTMPV2JjffoywS6skmKuoDKlOjTeSwT2niTtu8=";
  };

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    # https://github.com/clokep/celery-batches/pull/100
    "celery"
  ];

  dependencies = [ celery ];

  # requires a running celery
  doCheck = false;

  pythonImportsCheck = [ "celery_batches" ];

  meta = {
    description = "Allows processing of multiple Celery task requests together";
    homepage = "https://github.com/clokep/celery-batches";
    changelog = "https://github.com/clokep/celery-batches/blob/${src.tag}/CHANGELOG.rst";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
