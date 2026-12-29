{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hatch-fancy-pypi-readme,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "hijridate";
  version = "2.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "dralshehri";
    repo = "hijridate";
    tag = "v${version}";
    hash = "sha256-EFNpRJWp+SM2XIztqg7c5Azq40hPLP1t7UwMbwizAjU=";
  };

  build-system = [
    hatchling
    hatch-fancy-pypi-readme
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "hijridate" ];

  meta = {
    description = "Accurate Hijri-Gregorian date converter based on the Umm al-Qura calendar";
    homepage = "https://github.com/dralshehri/hijridate";
    changelog = "https://github.com/dralshehri/hijridate/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
  };
}
