{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  lark,
  setuptools,
}:

buildPythonPackage rec {
  pname = "bc-python-hcl2";
  version = "0.4.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bridgecrewio";
    repo = "python-hcl2";
    tag = version;
    hash = "sha256-4cpJHnqJuDOsiGTQjI/H7mx5mFHRPC3cAe6HF8lD4m4=";
  };

  build-system = [ setuptools ];

  dependencies = [ lark ];

  # This fork of python-hcl2 doesn't ship tests
  doCheck = false;

  pythonImportsCheck = [ "hcl2" ];

  meta = {
    description = "Parser for HCL2 written in Python using Lark";
    longDescription = ''
      This parser only supports HCL2 and isn't backwards compatible with HCL v1.
      It can be used to parse any HCL2 config file such as Terraform.
    '';
    homepage = "https://github.com/bridgecrewio/python-hcl2";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "hcl2tojson";
  };
}
