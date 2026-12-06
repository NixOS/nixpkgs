{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  # build-system
  setuptools,
  # dependencies
  duckdb,
  h5py,
  fastapi,
  numpy,
  mcap,
  mcap-ros2-support,
  pandas,
  plotly,
  polars,
  pyarrow,
  rich,
  typer,
  uvicorn,
  # tests
  httpx,
  pillow,
  psutil,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "rosbag-resurrector";
  version = "0.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "vikramnagashoka";
    repo = "rosbag-resurrector";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r1GwP9ObqtOTkQ41h4+GbiNgTfepvKhGywRv8/wPgk4=";
  };

  build-system = [ setuptools ];

  dependencies = [
    duckdb
    h5py
    fastapi
    numpy
    mcap
    mcap-ros2-support
    pandas
    plotly
    polars
    pyarrow
    rich
    typer
    uvicorn
  ];

  nativeCheckInputs = [
    httpx
    pillow
    psutil
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "resurrector" ];

  meta = {
    changelog = "https://github.com/vikramnagashoka/rosbag-resurrector/releases/tag/${finalAttrs.src.tag}";
    description = "Pandas-like analysis for robotics bag files with health checks, sync, ML export, semantic search, and WebSocket bridge.";
    homepage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    downloadPage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
