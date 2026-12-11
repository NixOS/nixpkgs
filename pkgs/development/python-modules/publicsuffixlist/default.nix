{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  pandoc,
  publicsuffix-list,
  pytestCheckHook,
  requests,
}:

buildPythonPackage (finalAttrs: {
  pname = "publicsuffixlist";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.2.20261209";
=======
<<<<<<< HEAD
  version = "1.1.2.20261209";
=======
  version = "1.1.2.20261213";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.2.20261213";
=======
  version = "1.1.2.20261209";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-dxOVCOv48wKJhQ7xET9FS26jfHcMLdOeqrCwqXg5T+k=";
=======
<<<<<<< HEAD
    hash = "sha256-dxOVCOv48wKJhQ7xET9FS26jfHcMLdOeqrCwqXg5T+k=";
=======
    hash = "sha256-Eo9+d7ajBAsy2wAJc6WbC2LkXMFWDtOiff6AJlITRSY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Eo9+d7ajBAsy2wAJc6WbC2LkXMFWDtOiff6AJlITRSY=";
=======
    hash = "sha256-dxOVCOv48wKJhQ7xET9FS26jfHcMLdOeqrCwqXg5T+k=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    rm publicsuffixlist/public_suffix_list.dat
    ln -s ${publicsuffix-list}/share/publicsuffix/public_suffix_list.dat publicsuffixlist/public_suffix_list.dat
  '';

  build-system = [ hatchling ];

  optional-dependencies = {
    update = [ requests ];
    readme = [ pandoc ];
  };

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "publicsuffixlist" ];

  enabledTestPaths = [ "publicsuffixlist/test.py" ];

  meta = {
    description = "Public Suffix List parser implementation";
    homepage = "https://github.com/ko-zu/psl";
    changelog = "https://github.com/ko-zu/psl/blob/v${finalAttrs.version}-gha/CHANGES.md";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "publicsuffixlist-download";
  };
})
