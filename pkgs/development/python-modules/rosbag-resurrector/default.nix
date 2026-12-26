{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchNpmDeps,

  # build-system
  setuptools,

  # dependencies
  duckdb,
  fastapi,
  h5py,
  httpx,
  mcap,
  mcap-ros2-support,
  numpy,
  pandas,
  pillow,
  plotly,
  polars,
  pyarrow,
  rich,
  typer,
  uvicorn,
  websockets,

  # nativeBuildInputs
  nodejs,
  npmHooks,

  # tests
  psutil,
  pytest-asyncio,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "rosbag-resurrector";
  version = "0.9.0";
  pyproject = true;

  # fetchers
  src = fetchFromGitHub {
    owner = "vikramnagashoka";
    repo = "rosbag-resurrector";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r1GwP9ObqtOTkQ41h4+GbiNgTfepvKhGywRv8/wPgk4=";
  };

  # this dashboard appears if you write resurrector dashboard
  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/${finalAttrs.npmRoot}";
    hash = "sha256-n1oPgRiC5UKeFVZQVh6l1x5CqUXf5PqmI1yUpA+yziY=";
  };

  npmRoot = "resurrector/dashboard/app";

  # python dependencies
  build-system = [
    setuptools
  ];

  dependencies = [
    duckdb
    fastapi
    h5py
    httpx
    mcap
    mcap-ros2-support
    numpy
    pandas
    pillow
    plotly
    polars
    pyarrow
    rich
    typer
    uvicorn
    websockets
  ];

  # dashboard specific dependencies
  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
  ];

  # The prebuilt dashboard is not functional
  postPatch = ''
    rm -rf resurrector/dashboard/static
  '';

  preBuild = ''
    npm --prefix $npmRoot run build
  '';

  nativeCheckInputs = [
    psutil
    pytest-asyncio
    pytestCheckHook
  ];

  disabledTests = [
    # 3 Flaky tests
    "bridge_keeps_serving_past_a_pipe_buffer_of_access_log"
    "start_works_when_log_dir_cannot_be_created"
    "bridge_streams_what_it_can_with_the_loaded_definitions"
  ];

  pythonImportsCheck = [ "resurrector" ];

  meta = {
    changelog = "https://github.com/vikramnagashoka/rosbag-resurrector/releases/tag/${finalAttrs.src.tag}";
    description = "Pandas-like analysis for robotics bag files with health checks, sync, ML export, semantic search, and WebSocket bridge";
    homepage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    downloadPage = "https://github.com/vikramnagashoka/rosbag-resurrector/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "resurrector";
  };
})
