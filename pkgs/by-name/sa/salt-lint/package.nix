{
  lib,
  fetchFromGitHub,
  python3Packages,
  versionCheckHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "salt-lint";
  version = "0.9.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "warpnet";
    repo = "salt-lint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Q/blaqDqs9gPrMfN+e1hkCi9IPMM0osPYTDsT6UODB4=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    pathspec
    pyyaml
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  nativeInputChecks = [
=======
<<<<<<< HEAD
  nativeInputChecks = [
=======
  nativeCheckInputs = [
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  nativeCheckInputs = [
=======
  nativeInputChecks = [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    python3Packages.pytestCheckHook
    versionCheckHook
  ];

  meta = {
    description = "Command-line utility that checks for best practices in SaltStack";
    homepage = "https://salt-lint.readthedocs.io/en/latest/";
    license = lib.licenses.mit;
    mainProgram = "salt-lint";
    maintainers = with lib.maintainers; [ genga898 ];
  };
})
