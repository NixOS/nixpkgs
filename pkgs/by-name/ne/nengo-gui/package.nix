{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "nengo-gui";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nengo";
    repo = "nengo-gui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nm5rHXKTzVxrhEJ/ajEFC7yMzYicn+5ubeB2fHhoLys=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    nengo
    jedi
  ];

  # checks req missing:
  #   pyimgur
  doCheck = false;

  meta = {
    description = "Nengo interactive visualizer";
    homepage = "https://nengo.ai/";
    license = lib.licenses.unfreeRedistributable;
    maintainers = [ ];
  };
})
