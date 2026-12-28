{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  pytestCheckHook,
  hypothesis,
}:

buildPythonPackage rec {
  pname = "hid-parser";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "usb-tools";
    repo = "python-hid-parser";
    tag = version;
    hash = "sha256-8aGyLTsBK5etwbqFkNinbLHCt20fsQEmuBvu3RrwCDA=";
  };

  # Works with flit 4 since it uses the [project] table:
  # https://github.com/pypa/flit/blob/4.2.0/doc/history.rst?plain=1#L77-L79
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "'flit_core >=3.2,<4'" "'flit_core'"
  '';

  build-system = [ flit-core ];

  nativeCheckInputs = [
    pytestCheckHook
    hypothesis
  ];

  pythonImportsCheck = [ "hid_parser" ];

  meta = {
    description = "Typed pure Python library to parse HID report descriptors";
    homepage = "https://github.com/usb-tools/python-hid-parser";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ilkecan ];
  };
}
