{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,

  # build-system
  hatchling,

  # dependencies
  doit,
  jupyter-core,
  pycparser,
}:

buildPythonPackage (finalAttrs: {
  pname = "jupyterlite-core";
  version = "0.8.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jupyterlite";
    repo = "jupyterlite";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5V4JtPBehL8op3SLdY1wVDaOzaAgBzo1RDu6BvKvwVE=";
  };

  sourceRoot = "${finalAttrs.src.name}/py/jupyterlite-core";

  build-system = [
    hatchling
  ];

  dependencies = [
    doit
    jupyter-core
    pycparser
  ];

  postPatch = ''
    # Files copied from the Nix store inherit read-only permissions, breaking subsequent writes/removals
    substituteInPlace jupyterlite_core/addons/base.py \
      --replace-fail "import shutil" "import shutil, stat" \
      --replace-fail "self.maybe_timestamp(dest)" \
        "[os.chmod(p, p.stat().st_mode | stat.S_IWUSR) for p in ([dest, *dest.rglob('*')] if dest.is_dir() else [dest]) if not p.is_symlink()]; self.maybe_timestamp(dest)"
  '';

  # upstream has no tests
  doCheck = false;

  pythonImportsCheck = [
    "jupyterlite_core"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex=^v(\\d+).(\\d+).(\\d+)$"
      "--use-github-releases"
    ];
  };

  meta = {
    description = "Wasm powered Jupyter running in the browser";
    homepage = "https://github.com/jupyterlite/jupyterlite";
    changelog = "https://github.com/jupyterlite/jupyterlite/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    mainProgram = "jupyter-lite";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [
      ngi
      jupyter
    ];
  };
})
