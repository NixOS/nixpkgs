{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  versioneer,

  # dependencies
  arviz,
  better-optimize,
  cachetools,
  cloudpickle,
  matplotlib,
  numpy,
  pandas,
  pytensor,
  rich,
  scipy,
  threadpoolctl,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "pymc";
  version = "6.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pymc-devs";
    repo = "pymc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-V6zTwg497J/F78wRb9y/1EJ4+HwJrm2rDr8/fqNQJTo=";
  };

  build-system = [
    setuptools
    versioneer
  ];

  pythonRelaxDeps = [
    "cachetools"
  ];
  dependencies = [
    arviz
    better-optimize
    cachetools
    cloudpickle
    # `matplotlib` is an undeclared runtime dependency: the default (`progressbar = True`) sampling
    # path imports it in `pymc/progress_bar/rich_progress.py`.
    matplotlib
    numpy
    pandas
    pytensor
    rich
    scipy
    threadpoolctl
    typing-extensions
  ];

  # The test suite is computationally intensive and test failures are not
  # indicative for package usability hence tests are disabled by default.
  doCheck = false;

  pythonImportsCheck = [ "pymc" ];

  meta = {
    description = "Bayesian estimation, particularly using Markov chain Monte Carlo (MCMC)";
    homepage = "https://github.com/pymc-devs/pymc";
    changelog = "https://github.com/pymc-devs/pymc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      nidabdella
    ];
  };
})
