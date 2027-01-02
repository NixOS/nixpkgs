{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "glob";
  version = "15.0.16";

  src = fetchFromGitHub {
    owner = "isaacs";
    repo = "node-glob";
    rev = "v${version}";
    hash = "sha256-2rymRrSeaG9+CU3gfrThseFcQ1MCaW6vBhiOhNWSRj0=";
  };

  npmDepsHash = "sha256-GuO/IQtKQuZBGObEyTvaek2xe0fKYrjXlM2lFP1ee3k=";

  dontNpmBuild = true;

  meta = {
    changelog = "https://github.com/isaacs/node-glob/blob/${src.rev}/changelog.md";
    description = "Little globber for Node.js";
    homepage = "https://github.com/isaacs/node-glob";
    license = lib.licenses.isc;
    mainProgram = "glob";
    maintainers = [ ];
  };
}
