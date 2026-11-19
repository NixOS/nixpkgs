{
  lib,
  buildPythonPackage,
  fetchPypi,
  nix-update-script,
  python,
  runCommand,
  rustPlatform,
}:

buildPythonPackage (finalAttrs: {
  pname = "grimp";
  version = "3.20";

  pyproject = true;

  # The GitHub repository does not commit a Cargo.lock, but the PyPI sdist
  # ships rust/Cargo.lock. Fetching the sdist is therefore the only way to
  # vendor the Rust dependencies reproducibly.
  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-9uMFLZzoWvLZMK1ShdLtUxHq0q8VQq3Z9y5YfvZ5wls=";
  };

  # The crate lives in rust/, so cargoSetupHook needs cargoRoot to locate the
  # lockfile it validates.
  cargoRoot = "rust";

  # importCargoLock cannot read a file inside the sdist tarball, so vendor
  # from the unpacked source instead.
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-2PsROjwHYmT95DUdLo3KalZ3RQF6d6u56hsQThu14E8=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  dependencies = [ ];

  # The sdist ships no Python test suite: upstream's tests/ directory exists
  # only in the git repository, and the bundled rust/tests are cargo tests
  # that maturinBuildHook does not run. The Python suite would additionally
  # need pytest, pytest-benchmark, pyyaml, syrupy, pytest-stub and the flask,
  # django, sqlalchemy and requests sample projects.
  doCheck = false;

  pythonImportsCheck = [ "grimp" ];

  passthru = {
    tests.build-graph =
      runCommand "grimp-build-graph"
        {
          nativeBuildInputs = [ (python.withPackages (_: [ finalAttrs.finalPackage ])) ];
        }
        ''
          python -c "import grimp; g = grimp.build_graph('grimp', include_external_packages=False); assert len(g.modules) > 0; print(len(g.modules))" > $out
          grep -qE '^[0-9]+$' $out
        '';

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Builds a queryable graph of the imports within one or more Python packages";
    homepage = "https://github.com/python-grimp/grimp";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
