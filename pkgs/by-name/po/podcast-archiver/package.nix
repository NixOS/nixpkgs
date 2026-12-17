{
  lib,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "podcast-archiver";
  version = "2.3.5";
  pyproject = true;
  src = python3Packages.fetchPypi {
    pname = "podcast_archiver";
    inherit (finalAttrs) version;
    hash = "sha256-HBV98SAtHOBeIwPX1ynk4eh7ogLLpvUcYCSziiI2uTc=";
  };
  build-system = [ python3Packages.poetry-core ];
  dependencies = with python3Packages; [
    feedparser
    platformdirs
    pydantic
    python-slugify
    pyyaml
    requests
    rich-click
    tqdm
  ];
  pythonImportsCheck = [ "podcast_archiver.cli" ];
  nativeInstallCheckInputs = [ versionCheckHook ];
  meta = {
    description = "Archive podcast episodes from RSS feeds";
    homepage = "https://codeberg.org/janw/podcast-archiver";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.pirate ];
    mainProgram = "podcast-archiver";
  };
})
