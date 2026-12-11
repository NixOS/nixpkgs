{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-rpm-spec";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.18.0";
=======
<<<<<<< HEAD
  version = "0.18.0";
=======
  version = "0.19.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.19.0";
=======
  version = "0.18.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bkircher";
    repo = "python-rpm-spec";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-k6hVgSF/07a2WvGN9GOokFSuyx5i+5owx1xQdLSQhwI=";
=======
<<<<<<< HEAD
    hash = "sha256-k6hVgSF/07a2WvGN9GOokFSuyx5i+5owx1xQdLSQhwI=";
=======
    hash = "sha256-868CyENTD90ZjVLK2rtW9rylxjmCg24bCga29rbYPR8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-868CyENTD90ZjVLK2rtW9rylxjmCg24bCga29rbYPR8=";
=======
    hash = "sha256-k6hVgSF/07a2WvGN9GOokFSuyx5i+5owx1xQdLSQhwI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ flit-core ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pyrpm.spec" ];

  meta = {
    description = "Python library for parsing RPM spec files";
    homepage = "https://github.com/bkircher/python-rpm-spec";
    changelog = "https://github.com/bkircher/python-rpm-spec/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ peti ];
  };
})
