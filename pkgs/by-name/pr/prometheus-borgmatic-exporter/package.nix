{
  lib,
  borgmatic,
  nixosTests,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "prometheus-borgmatic-exporter";
  version = "0.6.4";
  pyproject = true;

  # The python project is called borgmatic-exporter
  dontCheckPythonMetadata = true;

  src = fetchFromGitHub {
    owner = "maxim-mityutko";
    repo = "borgmatic-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AVPMfjSM2inZ105II1bOVgknPTAV7ZFRICGtZlaJDkQ=";
  };

  pythonRelaxDeps = [ "prometheus-client" ];

  build-system = with python3Packages; [ poetry-core ];

  propagatedBuildInputs = [
    borgmatic
  ]
  ++ (with python3Packages; [
    arrow
    click
    flask
    loguru
    pretty-errors
    prometheus-client
    timy
    waitress
    flask-caching
  ]);

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    pytest-mock
  ];

  __darwinAllowLocalNetworking = true;

  passthru.tests.borgmatic = nixosTests.prometheus-exporters.borgmatic;

  meta = {
    description = "Prometheus exporter for Borgmatic";
    homepage = "https://github.com/maxim-mityutko/borgmatic-exporter";
    changelog = "https://github.com/maxim-mityutko/borgmatic-exporter/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      flandweber
      weriomat
    ];
    mainProgram = "borgmatic-exporter";
    platforms = lib.platforms.unix;
  };
})
