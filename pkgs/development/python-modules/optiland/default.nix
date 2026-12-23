{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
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
  version = "0.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "optiland";
    repo = "optiland";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FCMmnERUK2CdFc0wwZymouXZAGgZ/D6m9AoJ7+RSayQ=";
  };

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
    # All of the type & value errors below are reported at:
    # https://github.com/optiland/optiland/issues/1404
    "tests/test_fileio/test_codev_writer.py::TestPrivateGlass::test_abbe_prv_matches_optiland_n" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestPrivateGlass::test_catalog_air_is_private" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestPrivateGlass::test_hikari_is_private" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestThicknessFromGlobalZ::test_thickness_solve_exported[backend=numpy]" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestThicknessFromGlobalZ::test_axial_mirror_negative_thickness[backend=numpy]" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestThicknessFromGlobalZ::test_mirror_then_lens_follows_the_fold_back[backend=numpy]" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestGlassWavelengthRange::test_outside_the_range_is_written_private" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_fileio/test_codev_writer.py::TestSpacingDirection::test_microscope20x_exports_with_global_z_spacings[backend=numpy]" # - TypeError: only 0-dimensional arrays can be converted to Python scalars
    "tests/test_polarization_coordinates.py::test_each_ray_can_have_its_own_frame_rotation" # - ValueError: Expected last dimension of `angles` to match number of sequence...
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
