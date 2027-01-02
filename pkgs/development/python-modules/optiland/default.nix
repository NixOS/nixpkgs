{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,
  stdenv,

  # build-system
  hatchling,
  versioningit,

  # dependencies
  matplotlib,
  numba,
  numpy,
  pandas,
  pyyaml,
  requests,
  scipy,
  seaborn,
  tabulate,
  typing-extensions,
  vtk,

  # tests
  mesa,
  pytestCheckHook,
  pytest-xdist,
  rich,
  writableTmpDirAsHomeHook,
  xvfb,

  # optional-dependencies
  pyside6,
  qtconsole,
  torch,
}:

buildPythonPackage (finalAttrs: {
  pname = "optiland";
  version = "0.7.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "optiland";
    repo = "optiland";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kbdmYgo+qpsEtEUjmTFBIavjJ7ZCwcDFj6e9zRJ3HbU=";
  };
  patches = [
    # From https://github.com/optiland/optiland/pull/1526, fixing a test
    # failure described at https://github.com/optiland/optiland/issues/1523
    (fetchpatch {
      url = "https://github.com/optiland/optiland/commit/690a46f59656a1677de6f08194d84f2879a6a8f0.patch";
      hash = "sha256-9jdjV3e2qbcZWlR+R1OWd948ojni0eGJE+qQG7HeN+Q=";
    })
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail \
        'default-version = "0.0.0+unknown"' \
        'default-version = "${finalAttrs.version}"'
  '';

  build-system = [
    hatchling
    versioningit
  ];

  dependencies = [
    matplotlib
    numba
    numpy
    pandas
    pyyaml
    requests
    scipy
    seaborn
    tabulate
    typing-extensions
    vtk
  ];

  passthru = {
    optional-dependencies = {
      gui = [
        pyside6
        qtconsole
      ];
      torch = [
        torch
      ];
    };
  };

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
    writableTmpDirAsHomeHook
    rich
  ]
  # The 3D viewer tests render with VTK's OpenGL2 backend, which needs an X
  # display and a GL implementation. Upstream's CI runs the suite under
  # xvfb-run with mesa, see .github/workflows/ci.yml.
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    mesa.llvmpipeHook
    xvfb
  ]
  # No need for optional-dependencies.gui, as the relevant tests requiring the
  # gui dependencies are disabled below.
  ++ finalAttrs.finalPackage.passthru.optional-dependencies.torch;

  preCheck = lib.optionalString stdenv.hostPlatform.isLinux ''
    export DISPLAY=:$((2000 + RANDOM % 1000))
    Xvfb "$DISPLAY" -screen 0 1280x1024x24 &
    xvfbPid=$!
  '';

  postCheck = lib.optionalString stdenv.hostPlatform.isLinux ''
    kill "$xvfbPid"
  '';

  disabledTestPaths = [
    # From some reason, importing pyside6 during tests causes a core dump of the
    # python interpreter, so we disable all GUI tests.
    "tests/gui/"
    # Flaky test according to the experience in:
    # https://github.com/NixOS/nixpkgs/pull/572833#issuecomment-6135335498
    "tests/test_materials.py::TestBaseMaterial::test_large_array_cache_key_avoids_python_scalar_overhead"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # https://github.com/optiland/optiland/issues/927
    "tests/regression/test_golden_snapshots.py::test_golden_snapshot[backend=numpy-wide_fov]"
    "tests/regression/test_golden_snapshots.py::test_golden_snapshot[backend=torch-wide_fov]"
    # These render through VTK, for which we have no virtual display on Darwin.
    "tests/visualization/test_viewer_3d_camera_and_export.py"
    "tests/visualization/system/test_gltf_export.py"
  ];

  pythonImportsCheck = [
    "optiland"
  ];

  meta = {
    description = "Comprehensive optical design, optimization, and analysis in Python, including GPU-accelerated and differentiable ray tracing via PyTorch";
    homepage = "https://github.com/optiland/optiland";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ doronbehar ];
    # Intentionally not setting optiland meta.mainProgram, as it is not
    # functional without additional qt6 and python libraries available. See
    # pkgs/by-name/op/optiland/package.nix for a derivation with a working GUI.
  };
})
