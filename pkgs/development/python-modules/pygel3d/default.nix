{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  cmake,
  ninja,

  # nativeBuildInputs
  autoPatchelfHook,
  pythonRelaxDepsHook,

  # dependencies
  numpy,
  plotly,
  scipy,
}:

buildPythonPackage (finalAttrs: {
  pname = "pygel3d";
  version = "0.8.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "janba";
    repo = "GEL";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hr67YOqxWhosBeE/8xn5ytSQ6bvB/wmGAglpONzu9Vg=";
  };

  # setup.py hardcodes -DUse_GLGraphics=ON, which makes CMake FetchContent
  # download and build GLFW at build time. The OpenGL viewer is only useful
  # interactively, so build the headless library instead; with the option off
  # CMakeLists.txt already excludes src/PyGEL/Viewer.cpp from the PyGEL target.
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "-DUse_GLGraphics=ON" "-DUse_GLGraphics=OFF"
  '';

  build-system = [
    setuptools
    cmake
    ninja
  ];

  nativeBuildInputs = [
    autoPatchelfHook
    pythonRelaxDepsHook
  ];

  dependencies = [
    numpy
    plotly
    scipy
  ];

  # Upstream pins plotly <6; nixpkgs ships plotly 6 and the modules used here
  # (plotly.graph_objects) still work with it.
  pythonRelaxDeps = [ "plotly" ];

  # setup.py configures and builds the CMake project itself.
  dontUseCmakeConfigure = true;

  pythonImportsCheck = [
    "pygel3d"
    "pygel3d.hmesh"
    "pygel3d.graph"
    "pygel3d.jupyter_display"
    "pygel3d.spatial"
  ];

  meta = {
    description = "Python bindings for the GEL polygonal mesh processing library";
    homepage = "https://github.com/janba/GEL";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
