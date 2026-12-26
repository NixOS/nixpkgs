{
  buildPythonPackage,
  cacert,
  fetchFromGitHub,
  freezegun,
  httmock,
  lib,
  pytestCheckHook,
  requests,
  setuptools,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "snowplow-tracker";
  version = "1.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "snowplow";
    repo = "snowplow-python-tracker";
    tag = finalAttrs.version;
    hash = "sha256-uLVX5dTGWGjeDciOsYeDwJuMMpaJ0nyTIWqJNb6E5II=";
  };

  build-system = [ setuptools ];

  dependencies = [
    requests
    typing-extensions
  ];

  pythonImportsCheck = [ "snowplow_tracker" ];

  nativeCheckInputs = [
    cacert
    httmock
    freezegun
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/snowplow/snowplow-python-tracker/blob/${finalAttrs.src.tag}/CHANGES.txt";
    description = "Add analytics to your Python and Django apps, webapps and games";
    homepage = "https://github.com/snowplow/snowplow-python-tracker";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
