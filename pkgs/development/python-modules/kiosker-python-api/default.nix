{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  httpx,
}:

buildPythonPackage (finalAttrs: {
  pname = "kiosker-python-api";
  version = "1.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Top-North";
    repo = "kiosker-python";
    tag = finalAttrs.version;
    hash = "sha256-WVvZM20xWXQ1SZQICNXI5n27EyRCe1lm97J1+Beps7E=";
  };

  build-system = [ hatchling ];

  dependencies = [ httpx ];

  # Tests require a live Kiosker device (HOST/TOKEN env vars).
  doCheck = false;

  pythonImportsCheck = [ "kiosker" ];

  meta = {
    description = "Python wrapper for the Kiosker API";
    homepage = "https://github.com/Top-North/kiosker-python";
    changelog = "https://github.com/Top-North/kiosker-python/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
