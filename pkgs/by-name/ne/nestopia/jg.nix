{
  lib,
  stdenvNoCC,
  fetchFromGitLab,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "jg";
  version = "2.0.0";

  src = fetchFromGitLab {
    owner = "jgemu";
    repo = "jg";
    tag = finalAttrs.version;
    hash = "sha256-tBZQlMprO1JguavOJAM8oR27D7pwkrmxWUNzRd1O9x4=";
  };

  __structuredAttrs = true;

  # Header-only: the Makefile only has an install target.
  dontBuild = true;

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  meta = {
    description = "Jolly Good API, a plugin API for emulators";
    homepage = "https://gitlab.com/jgemu/jg";
    changelog = "https://gitlab.com/jgemu/jg/-/blob/${finalAttrs.version}/ChangeLog";
    license = lib.licenses.zlib;
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.all;
  };
})
