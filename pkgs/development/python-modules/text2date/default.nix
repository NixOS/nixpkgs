{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  numpy,
  threadpoolctl,
  tzdata,
}:

buildPythonPackage (finalAttrs: {
  pname = "text2date";
  version = "0.1.3";
  pyproject = true;

  # The model weights are not in git (upstream fetches them from Hugging Face
  # before building), but the sdist bundles them
  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-e9kEq7kimXuJcqJv+eJ7d2uO7z2teBuQ1lJjkrDiWrs=";
  };

  # The worker subprocess can't see the site dirs Nix wrappers add at runtime
  postPatch = ''
    substituteInPlace text2date/worker.py \
      --replace-fail \
        'return {**os.environ, **ONE_THREAD}' \
        'return {**os.environ, **ONE_THREAD, "PYTHONPATH": os.pathsep.join(sys.path)}'
  '';

  build-system = [ hatchling ];

  dependencies = [
    numpy
    threadpoolctl
    tzdata
  ];

  pythonImportsCheck = [ "text2date" ];

  meta = {
    description = "Finds the date ranges in a question (\"last week\", \"early 2024\") with a small numpy model";
    homepage = "https://github.com/hindsightai/text2date";
    changelog = "https://github.com/hindsightai/text2date/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ brudel ];
  };
})
