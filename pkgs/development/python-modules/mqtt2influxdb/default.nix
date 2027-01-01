{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  influxdb,
  jsonpath-ng,
  paho-mqtt,
  py-expression-eval,
  pyaml,
  pycron,
  pytestCheckHook,
  schema,
  hatchling,
  click,
  influxdb3-python,
  pydantic,
}:

buildPythonPackage rec {
  pname = "mqtt2influxdb";
  version = "2.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "hardwario";
    repo = "mqtt2influxdb";
    tag = "v${version}";
    hash = "sha256-9HV68QEQWxawqSuWq5aPRVBzvKC5981bog97Ra9Bp/8=";
  };

  build-system = [ hatchling ];

  dependencies = [
    influxdb
    jsonpath-ng
    paho-mqtt
    py-expression-eval
    pyaml
    pycron
    schema
    click
    influxdb3-python
    pydantic
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "mqtt2influxdb" ];

  meta = {
    description = "Flexible MQTT to InfluxDB Bridge";
    homepage = "https://github.com/hardwario/mqtt2influxdb";
    changelog = "https://github.com/hardwario/mqtt2influxdb/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ cynerd ];
    mainProgram = "mqtt2influxdb";
  };
}
