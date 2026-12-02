{
  lib,
  buildDartApplication,
  fetchFromGitHub,
}:

buildDartApplication (finalAttrs: {
  pname = "fvm";
  version = "4.3.1";

  src = fetchFromGitHub {
    owner = "btwld";
    repo = "fvm";
    tag = finalAttrs.version;
    hash = "sha256-6NQbcPb8J/xUG289c/51Ck4Ms/ceXq50V0bbWq4iAeU=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  meta = {
    description = "Simple CLI to manage Flutter SDK versions";
    homepage = "https://github.com/btwld/fvm";
    license = lib.licenses.mit;
    mainProgram = "fvm";
    maintainers = [ ];
  };
})
