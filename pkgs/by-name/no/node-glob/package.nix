{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "glob";
  version = "15.0.0";

  src = fetchFromGitHub {
    owner = "isaacs";
    repo = "node-glob";
    rev = "v${version}";
    hash = "sha256-WMMZZHSI3O8aviKvqZcYO5E/L+sFYeDHVf58kccW4e8=";
  };

  npmDepsHash = "sha256-MzcjYeqDscGav3FVehzjM6nWKrcWOT4b4zCo5yCn4Js=";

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
