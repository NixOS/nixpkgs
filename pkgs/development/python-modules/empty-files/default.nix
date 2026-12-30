{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  requests,
}:

buildPythonPackage rec {
  pname = "empty-files";
  version = "0.0.10";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "approvals";
    repo = "EmptyFiles.Python";
    tag = "v${version}";
    hash = "sha256-1cM88WSeEyMuKlQITphuInqlU7jr+P5guaQo+h8EStg=";
  };

  postPatch = ''
    echo 'version_number = "v0.0.10"' > empty_files/version.py
  '';

  propagatedBuildInputs = [ requests ];

  # cyclic dependency with approvaltests
  doCheck = false;

  pythonImportsCheck = [ "empty_files" ];

  meta = {
    description = "Null Object pattern for files";
    homepage = "https://github.com/approvals/EmptyFiles.Python";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
