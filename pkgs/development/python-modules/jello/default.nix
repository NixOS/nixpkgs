{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  installShellFiles,
  pygments,
  unittestCheckHook,
}:

buildPythonPackage rec {
  pname = "jello";
  version = "2.0.0";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "kellyjonbrazil";
    repo = "jello";
    tag = "v${version}";
    hash = "sha256-ew2+wAM5e0bvaxK5YbfrOAdXuYHRDDwx+mRufkQhpFw=";
  };

  nativeBuildInputs = [ installShellFiles ];

  propagatedBuildInputs = [ pygments ];

  nativeCheckInputs = [ unittestCheckHook ];

  pythonImportsCheck = [ "jello" ];

  postInstall = ''
    installManPage man/jello.1
  '';

  meta = {
    description = "CLI tool to filter JSON and JSON Lines data with Python syntax";
    mainProgram = "jello";
    homepage = "https://github.com/kellyjonbrazil/jello";
    changelog = "https://github.com/kellyjonbrazil/jello/blob/${src.tag}/CHANGELOG";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
