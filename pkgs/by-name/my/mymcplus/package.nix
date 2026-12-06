{
  lib,
  fetchFromSourcehut,
  python3Packages,
  wrapGAppsHook3,
  gitUpdater,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mymcplus";
  version = "3.0.5";
  pyproject = true;

  src = fetchFromSourcehut {
    owner = "~thestr4ng3r";
    repo = "mymcplus";
    rev = "v${finalAttrs.version}";
    hash = "sha256-GFReOgM8zi5oyePpJm5HxtizUVqqUUINTRwyG/LGWB8=";
  };

  nativeBuildInputs = [
    wrapGAppsHook3
  ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    pyopengl
    wxpython
  ];

  pythonImportsCheck = [ "mymcplus" ];

  # nix-update mistakes the commits of upstream's lightweight tags for versions
  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    homepage = "https://git.sr.ht/~thestr4ng3r/mymcplus";
    description = "PlayStation 2 memory card manager";
    mainProgram = "mymcplus";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
  };
})
