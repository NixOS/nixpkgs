{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  guidata,
  hdf5plugin,
  plotpy,
  psutil,
  sigima,

  # optional-dependencies
  pyqt5,

  # tests
  pytestCheckHook,
  qt6,
  pyqt6,
}:

buildPythonPackage (finalAttrs: {
  pname = "sigimax";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.1";
=======
<<<<<<< HEAD
  version = "1.1.1";
=======
  version = "1.1.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.3";
=======
  version = "1.1.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "DataLab-Platform";
    repo = "SigimaX";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-OrbAjw4wS9Fcg34ViO1bwWtZinipPIC50L9QYDr0iNs=";
=======
<<<<<<< HEAD
    hash = "sha256-OrbAjw4wS9Fcg34ViO1bwWtZinipPIC50L9QYDr0iNs=";
=======
    hash = "sha256-TZs1fPYYqdATPrlwQq0FHhXLIh5Kw2zTplm04F8+BaI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-TZs1fPYYqdATPrlwQq0FHhXLIh5Kw2zTplm04F8+BaI=";
=======
    hash = "sha256-OrbAjw4wS9Fcg34ViO1bwWtZinipPIC50L9QYDr0iNs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    guidata
    hdf5plugin
    plotpy
    psutil
    sigima
  ];

  optional-dependencies = {
    qt = [
      pyqt5
    ];
  };

  pythonImportsCheck = [
    "sigimax"
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pyqt6
  ];

  preCheck = ''
    export QT_PLUGIN_PATH="${lib.getBin qt6.qtbase}/${qt6.qtbase.qtPluginPrefix}:${qt6.qtsvg}/${qt6.qtbase.qtPluginPrefix}"
    export QT_QPA_PLATFORM=offscreen
  '';

  meta = {
    description = "Reusable GUI components and application utilities for DataLab";
    homepage = "https://github.com/DataLab-Platform/SigimaX";
    changelog = "https://github.com/DataLab-Platform/SigimaX/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.bsd3;
    teams = with lib.teams; [ ngi ];
  };
})
