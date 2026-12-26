{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
}:

buildNpmPackage rec {
  pname = "node-pre-gyp";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "mapbox";
    repo = "node-pre-gyp";
    tag = "v${version}";
    hash = "sha256-fVyN/itrAYbXSNVz1ZPR62+L9EFa1eQTtVWn+PQoMAk=";
  };

  npmDepsHash = "sha256-qPCXdt13OwC32oJdwX3136JmUYPWFAgNGYuyQm7+S1Y=";

  dontNpmBuild = true;

  postInstall = ''
    mv $out/bin/@mapbox/node-pre-gyp $out/bin
    rmdir $out/bin/@mapbox
  '';

  meta = {
    changelog = "https://github.com/mapbox/node-pre-gyp/blob/${src.rev}/CHANGELOG.md";
    description = "Node.js tool for easy binary deployment of C++ addons";
    homepage = "https://github.com/mapbox/node-pre-gyp";
    license = lib.licenses.bsd3;
    mainProgram = "node-pre-gyp";
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
