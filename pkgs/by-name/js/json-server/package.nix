{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "json-server";
  version = "2.0.0-rc.3";

  src = fetchFromGitHub {
    owner = "typicode";
    repo = "json-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+rD9WPxq4aNGAgOhy8yxvRi2fvqVoLX730+vN4sSgd0=";
  };

  npmDepsHash = "sha256-jckA217llyi+G51h3uNlx1/eHF3zoNRizTL3iuU3jOY=";

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=unstable" ]; };

  meta = {
    description = "Get a full fake REST API with zero coding in less than 30 seconds";
    homepage = "https://github.com/typicode/json-server";
    license = lib.licenses.fairsource09;
    maintainers = [ ];
  };
})
