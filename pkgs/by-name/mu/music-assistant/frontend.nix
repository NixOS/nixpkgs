{
  lib,
  buildPythonPackage,
  fetchurl,
  music-assistant,
  setuptools,
}:

buildPythonPackage rec {
  pname = "music-assistant-frontend";
  version = "2.17.405.post1";
  pyproject = true;

  src = fetchurl {
    url = "https://github.com/music-assistant/frontend/releases/download/${version}/music_assistant_frontend-${version}.tar.gz";
    hash = "sha256-xr4Era5cBfnJYCZe8E8okGjJ/hCH574WTeqhiUIY/o8=";
  };

  build-system = [ setuptools ];

  doCheck = false;

  pythonImportsCheck = [ "music_assistant_frontend" ];

  meta = {
    changelog = "https://github.com/music-assistant/frontend/releases/tag/${version}";
    description = "Music Assistant frontend";
    homepage = "https://github.com/music-assistant/frontend";
    license = lib.licenses.asl20;
    inherit (music-assistant.meta) maintainers;
  };
}
