{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  home-assistant,
  unittestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyotp";
  version = "2.12.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pyauth";
    repo = "pyotp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6uKuPLQmcm0AUdtrelF0GwrzCR7YpOWXVf2ozcYwPWw=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [ unittestCheckHook ];

  pythonImportsCheck = [ "pyotp" ];

  passthru.tests = {
    home-assistant = home-assistant.tests.components.otp;
  };

  meta = {
    changelog = "https://github.com/pyauth/pyotp/blob/v${finalAttrs.version}/Changes.rst";
    description = "Python One Time Password Library";
    homepage = "https://github.com/pyauth/pyotp";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
