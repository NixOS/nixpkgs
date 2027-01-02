{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  wagtail,
  dj-database-url,
  python,
}:

buildPythonPackage rec {
  pname = "wagtail-modeladmin";
  version = "2.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wagtail-nest";
    repo = "wagtail-modeladmin";
    tag = "v${version}";
    hash = "sha256-yrmG1Qyx2ULkKhKY/ltip3RE1TdzZqtC8nwdU+7wMxM=";
  };

  # TODO: remove once
  # https://github.com/wagtail-nest/wagtail-modeladmin/pull/67 has been merged
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'flit_core >=3.2,<4' 'flit_core'
  '';

  build-system = [ flit-core ];

  dependencies = [
    wagtail
  ];

  nativeCheckInputs = [ dj-database-url ];

  pythonImportsCheck = [ "wagtail_modeladmin" ];

  checkPhase = ''
    runHook preCheck

    ${python.interpreter} testmanage.py test

    runHook postCheck
  '';

  meta = {
    description = "Add any model in your project to the Wagtail admin. Formerly wagtail.contrib.modeladmin";
    homepage = "https://github.com/wagtail-nest/wagtail-modeladmin";
    changelog = "https://github.com/wagtail/wagtail-modeladmin/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ sephi ];
  };
}
