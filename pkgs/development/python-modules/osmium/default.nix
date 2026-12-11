{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cmake,
  libosmium,
  protozero,
  expat,
  bzip2,
  zlib,
  pybind11,
  pytest-httpserver,
  pytestCheckHook,
  scikit-build-core,
  ninja,
  shapely,
  werkzeug,
  isPyPy,
  lz4,
  requests,
}:

buildPythonPackage rec {
  pname = "osmium";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.3.2";
=======
<<<<<<< HEAD
  version = "4.3.2";
=======
  version = "4.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.4.0";
=======
  version = "4.3.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  disabled = isPyPy;

  src = fetchFromGitHub {
    owner = "osmcode";
    repo = "pyosmium";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Bwk/PKxzT2sP3HZihG4hXOPAnChr7BJwx6Z2d2+Y/20=";
=======
<<<<<<< HEAD
    hash = "sha256-Bwk/PKxzT2sP3HZihG4hXOPAnChr7BJwx6Z2d2+Y/20=";
=======
    hash = "sha256-vUiU9xGAC3yofjXAwdGM2waSpZu0IT2m/8FrrxiI24Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-vUiU9xGAC3yofjXAwdGM2waSpZu0IT2m/8FrrxiI24Q=";
=======
    hash = "sha256-Bwk/PKxzT2sP3HZihG4hXOPAnChr7BJwx6Z2d2+Y/20=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    scikit-build-core
    ninja
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    libosmium
    protozero
    expat
    bzip2
    zlib
    pybind11
    lz4
  ];

  dependencies = [ requests ];

  preBuild = "cd ..";

  nativeCheckInputs = [
    pytestCheckHook
    shapely
    werkzeug
    pytest-httpserver
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Python bindings for libosmium";
    homepage = "https://osmcode.org/pyosmium";
    changelog = "https://github.com/osmcode/pyosmium/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ sikmir ];
  };
}
